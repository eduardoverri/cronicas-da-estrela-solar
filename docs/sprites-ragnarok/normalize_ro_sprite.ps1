param(
    [string]$RawDir = "$PSScriptRoot\raw",
    [string]$OutDir = "$PSScriptRoot",
    [int]$BgTolerance = 85,
    [int]$TargetCharHeight = 96
)

Add-Type -AssemblyName System.Drawing

$csharp = @"
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;

public static class RoSpriteNormalizer {
    private static double ColorDist(Color a, Color b) {
        double dr = a.R - b.R;
        double dg = a.G - b.G;
        double db = a.B - b.B;
        return Math.Sqrt(dr * dr + dg * dg + db * db);
    }

    private static bool IsMagentaish(Color c) {
        return c.R > c.G + 30 && c.B > c.G + 30;
    }

    public static void Process(string inputPath, string outputPath, int canvasSize, int targetCharH, int tolerance) {
        using (var srcRaw = new Bitmap(inputPath))
        using (var bmp = new Bitmap(srcRaw.Width, srcRaw.Height, PixelFormat.Format32bppArgb)) {
            using (var g = Graphics.FromImage(bmp)) {
                g.DrawImage(srcRaw, 0, 0, srcRaw.Width, srcRaw.Height);
            }

            int w = bmp.Width;
            int h = bmp.Height;
            bool[,] transparent = new bool[w, h];
            Color bg = bmp.GetPixel(0, 0);

            // 1. Edge flood-fill to remove flat backdrop
            var q = new Queue<Point>();
            bool[,] visited = new bool[w, h];
            Action<int, int> tryEnqueue = (x, y) => {
                if (x < 0 || y < 0 || x >= w || y >= h || visited[x, y]) return;
                visited[x, y] = true;
                Color c = bmp.GetPixel(x, y);
                if (c.A < 128 || ColorDist(c, bg) <= tolerance) {
                    transparent[x, y] = true;
                    q.Enqueue(new Point(x, y));
                }
            };

            for (int x = 0; x < w; x++) { tryEnqueue(x, 0); tryEnqueue(x, h - 1); }
            for (int y = 0; y < h; y++) { tryEnqueue(0, y); tryEnqueue(w - 1, y); }

            int[] dx = { 1, -1, 0, 0 };
            int[] dy = { 0, 0, 1, -1 };
            while (q.Count > 0) {
                var p = q.Dequeue();
                for (int i = 0; i < 4; i++) {
                    tryEnqueue(p.X + dx[i], p.Y + dy[i]);
                }
            }

            // 1b. Clear enclosed magenta pockets (armpits, weapon gaps)
            if (IsMagentaish(bg)) {
                for (int y = 0; y < h; y++) {
                    for (int x = 0; x < w; x++) {
                        if (transparent[x, y]) continue;
                        Color c = bmp.GetPixel(x, y);
                        if (IsMagentaish(c) && ColorDist(c, bg) <= tolerance * 1.45) {
                            transparent[x, y] = true;
                        }
                    }
                }
            }

            // 2. Two-pass fringe decontamination against magenta halo
            for (int pass = 0; pass < 2; pass++) {
                bool[,] strip = new bool[w, h];
                for (int y = 1; y < h - 1; y++) {
                    for (int x = 1; x < w - 1; x++) {
                        if (transparent[x, y]) continue;
                        bool nearTrans = transparent[x - 1, y] || transparent[x + 1, y] || transparent[x, y - 1] || transparent[x, y + 1];
                        if (nearTrans) {
                            Color c = bmp.GetPixel(x, y);
                            if (IsMagentaish(c) && ColorDist(c, bg) <= tolerance * 1.9) {
                                strip[x, y] = true;
                            }
                        }
                    }
                }
                for (int y = 0; y < h; y++) {
                    for (int x = 0; x < w; x++) {
                        if (strip[x, y]) transparent[x, y] = true;
                    }
                }
            }

            int minX = w, minY = h, maxX = -1, maxY = -1;
            for (int y = 0; y < h; y++) {
                for (int x = 0; x < w; x++) {
                    if (transparent[x, y]) {
                        bmp.SetPixel(x, y, Color.FromArgb(0, 0, 0, 0));
                    } else {
                        if (x < minX) minX = x;
                        if (y < minY) minY = y;
                        if (x > maxX) maxX = x;
                        if (y > maxY) maxY = y;
                    }
                }
            }

            if (maxX < minX || maxY < minY) {
                throw new Exception("No opaque pixels remaining: " + inputPath);
            }

            int cropW = maxX - minX + 1;
            int cropH = maxY - minY + 1;
            int maxAllowedW = canvasSize - 8;
            double scale = Math.Min((double)targetCharH / cropH, (double)maxAllowedW / cropW);
            int drawW = Math.Max(1, (int)Math.Round(cropW * scale));
            int drawH = Math.Max(1, (int)Math.Round(cropH * scale));
            int offsetX = (canvasSize - drawW) / 2;
            int offsetY = (canvasSize - 4) - drawH; // Bottom-Center with 4px pad

            using (var cropped = bmp.Clone(new Rectangle(minX, minY, cropW, cropH), PixelFormat.Format32bppArgb))
            using (var outBmp = new Bitmap(canvasSize, canvasSize, PixelFormat.Format32bppArgb)) {
                using (var g = Graphics.FromImage(outBmp)) {
                    g.Clear(Color.FromArgb(0, 0, 0, 0));
                    g.InterpolationMode = InterpolationMode.NearestNeighbor;
                    g.PixelOffsetMode = PixelOffsetMode.Half;
                    g.SmoothingMode = SmoothingMode.None;
                    g.DrawImage(cropped, new Rectangle(offsetX, offsetY, drawW, drawH));
                }

                // Enforce hard alpha + remove any residual edge magenta
                int opaqueCount = 0;
                int transCount = 0;
                var colors = new HashSet<int>();
                for (int y = 0; y < canvasSize; y++) {
                    for (int x = 0; x < canvasSize; x++) {
                        Color c = outBmp.GetPixel(x, y);
                        if (c.A < 128) {
                            outBmp.SetPixel(x, y, Color.FromArgb(0, 0, 0, 0));
                            transCount++;
                        } else {
                            Color clean = Color.FromArgb(255, c.R, c.G, c.B);
                            outBmp.SetPixel(x, y, clean);
                            colors.Add(clean.ToArgb());
                            opaqueCount++;
                        }
                    }
                }

                outBmp.Save(outputPath, ImageFormat.Png);
                Console.WriteLine(string.Format(
                    "RO_QA_OK | {0} | Canvas={1}x{1} | SpriteBox={2}x{3} | OpaquePx={4} | TransPx={5} | Colors={6}",
                    Path.GetFileName(outputPath), canvasSize, drawW, drawH, opaqueCount, transCount, colors.Count
                ));
            }
        }
    }

    public static void BuildPreviewSheet(string[] spritePaths, string outPath) {
        int count = spritePaths.Length;
        int colW = 420;
        int sheetW = Math.Max(420, count * colW);
        int sheetH = 540;
        using (var sheet = new Bitmap(sheetW, sheetH, PixelFormat.Format32bppArgb))
        using (var g = Graphics.FromImage(sheet)) {
            Color c1 = Color.FromArgb(255, 36, 40, 54);
            Color c2 = Color.FromArgb(255, 48, 53, 70);
            using (var b1 = new SolidBrush(c1))
            using (var b2 = new SolidBrush(c2)) {
                for (int y = 0; y < sheetH; y += 12) {
                    for (int x = 0; x < sheetW; x += 12) {
                        g.FillRectangle(((x / 12 + y / 12) % 2 == 0) ? b1 : b2, x, y, 12, 12);
                    }
                }
            }

            g.InterpolationMode = InterpolationMode.NearestNeighbor;
            g.PixelOffsetMode = PixelOffsetMode.Half;
            g.SmoothingMode = SmoothingMode.None;

            for (int i = 0; i < count; i++) {
                using (var sp = new Bitmap(spritePaths[i])) {
                    int baseX = i * colW;
                    // 1x native (128x128)
                    g.DrawImage(sp, new Rectangle(baseX + 18, 18, 128, 128));
                    // 3x zoomed (384x384)
                    g.DrawImage(sp, new Rectangle(baseX + 18, 150, 384, 384));
                }
            }

            sheet.Save(outPath, ImageFormat.Png);
            Console.WriteLine("RO_PREVIEW_OK | " + outPath);
        }
    }
}
"@

Add-Type -TypeDefinition $csharp -ReferencedAssemblies System.Drawing

$outputs = @()
foreach ($name in @("kael", "bram")) {
    $rawFile = Get-ChildItem -Path $RawDir -Filter "${name}_ro_raw.*" | Select-Object -First 1
    if ($rawFile) {
        $outPath = Join-Path $OutDir "${name}_ro_128x128.png"
        [RoSpriteNormalizer]::Process($rawFile.FullName, $outPath, 128, $TargetCharHeight, $BgTolerance)
        $outputs += $outPath
    }
}

if ($outputs.Count -gt 0) {
    $previewOut = Join-Path $OutDir "ro_preview_sheet.png"
    [RoSpriteNormalizer]::BuildPreviewSheet($outputs, $previewOut)
}
