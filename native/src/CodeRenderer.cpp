#include "CodeRenderer.h"
#include <shlwapi.h>
#include <fstream>
#include <sstream>
#include <vector>
#include <string>
#include <algorithm>
#include <cmath>

#pragma comment(lib, "shlwapi.lib")
#pragma comment(lib, "gdiplus.lib")

bool CodeRenderer::IsSupportedExtension(const std::wstring& ext) {
    std::wstring lowerExt = ext;
    std::transform(lowerExt.begin(), lowerExt.end(), lowerExt.begin(), ::towlower);
    for (const auto& supp : kSupportedCodeExtensions) {
        if (lowerExt == supp) return true;
    }
    return false;
}

HBITMAP CodeRenderer::GdiplusBitmapToHBitmap(Gdiplus::Bitmap* pBmp, int width, int height) {
    if (!pBmp) return nullptr;

    BITMAPINFO bmi = {0};
    bmi.bmiHeader.biSize = sizeof(BITMAPINFOHEADER);
    bmi.bmiHeader.biWidth = width;
    bmi.bmiHeader.biHeight = -height;
    bmi.bmiHeader.biPlanes = 1;
    bmi.bmiHeader.biBitCount = 32;
    bmi.bmiHeader.biCompression = BI_RGB;

    void* pBits = nullptr;
    HDC hdc = GetDC(nullptr);
    HBITMAP hBitmap = CreateDIBSection(hdc, &bmi, DIB_RGB_COLORS, &pBits, nullptr, 0);
    ReleaseDC(nullptr, hdc);

    if (!hBitmap || !pBits) {
        if (hBitmap) DeleteObject(hBitmap);
        return nullptr;
    }

    Gdiplus::BitmapData bmpData;
    Gdiplus::Rect rect(0, 0, width, height);
    if (pBmp->LockBits(&rect, Gdiplus::ImageLockModeRead, PixelFormat32bppARGB, &bmpData) == Gdiplus::Ok) {
        int dstStride = width * 4;
        for (int y = 0; y < height; ++y) {
            memcpy((BYTE*)pBits + y * dstStride, (BYTE*)bmpData.Scan0 + y * bmpData.Stride, dstStride);
        }
        pBmp->UnlockBits(&bmpData);
    }

    return hBitmap;
}

CodeThumbnailResult CodeRenderer::RenderThumbnail(const std::wstring& filePath, UINT cx) {
    std::wstring ext = PathFindExtensionW(filePath.c_str());
    std::transform(ext.begin(), ext.end(), ext.begin(), ::towlower);

    // Read up to 8KB of text
    std::ifstream file(filePath, std::ios::binary);
    if (!file.is_open()) {
        return CodeThumbnailResult();
    }

    std::vector<BYTE> buffer(8192);
    file.read((char*)buffer.data(), buffer.size());
    std::streamsize bytesRead = file.gcount();
    buffer.resize((size_t)bytesRead);

    return RenderFromMemory(buffer.data(), buffer.size(), ext, cx);
}

static std::wstring GetBadgeLabel(const std::wstring& ext, const std::string& text) {
    if (!ext.empty()) {
        std::wstring clean = (ext[0] == L'.') ? ext.substr(1) : ext;
        std::transform(clean.begin(), clean.end(), clean.begin(), ::towupper);
        if (clean == L"MARKDOWN") return L"MD";
        if (!clean.empty()) return clean;
    }
    // Fallback content detection when stream has no filename
    if (!text.empty()) {
        size_t first = text.find_first_not_of(" \t\r\n");
        if (first != std::string::npos) {
            if (text[first] == '{' || text[first] == '[') return L"JSON";
            if (text[first] == '#') return L"MD";
            if (text[first] == '<') return L"XML";
        }
    }
    return L"TXT";
}

static Gdiplus::Color GetBadgeColor(const std::wstring& badge) {
    if (badge == L"JSON" || badge == L"YAML" || badge == L"YML" || badge == L"TOML") {
        return Gdiplus::Color(255, 217, 119, 6); // Amber
    }
    if (badge == L"MD") {
        return Gdiplus::Color(255, 124, 58, 237); // Violet
    }
    if (badge == L"JS" || badge == L"MJS" || badge == L"CJS" || badge == L"JSX") {
        return Gdiplus::Color(255, 202, 138, 4); // Gold
    }
    if (badge == L"TS" || badge == L"TSX" || badge == L"DART" || badge == L"GO") {
        return Gdiplus::Color(255, 2, 132, 199); // Sky Blue
    }
    if (badge == L"CSS" || badge == L"SCSS" || badge == L"SASS" || badge == L"LESS") {
        return Gdiplus::Color(255, 8, 145, 178); // Cyan
    }
    if (badge == L"PY" || badge == L"PYW" || badge == L"SH" || badge == L"BASH" || badge == L"SQL") {
        return Gdiplus::Color(255, 5, 150, 105); // Emerald
    }
    if (badge == L"CPP" || badge == L"C" || badge == L"H" || badge == L"HPP" || badge == L"CS" || badge == L"RS") {
        return Gdiplus::Color(255, 79, 70, 229); // Indigo
    }
    if (badge == L"JAVA" || badge == L"KT" || badge == L"SWIFT" || badge == L"RB" || badge == L"PHP") {
        return Gdiplus::Color(255, 225, 29, 72); // Rose
    }
    return Gdiplus::Color(255, 71, 85, 105); // Slate
}

CodeThumbnailResult CodeRenderer::RenderFromMemory(const BYTE* data, size_t size, const std::wstring& ext, UINT cx) {
    CodeThumbnailResult res;
    // A4 portrait full-height dimensions
    int targetH = (int)cx;
    if (targetH < 64) targetH = 64;
    if (targetH > 1024) targetH = 1024;
    int targetW = (std::max)(1, (int)(targetH * 0.77f));
    res.width = targetW;
    res.height = targetH;
    res.alphaType = WTSAT_RGB;

    // Convert raw bytes to lines of wide strings
    std::string text((const char*)data, (std::min)(size, (size_t)4096));
    std::wstring badgeText = GetBadgeLabel(ext, text);
    bool isDocStyle = (badgeText == L"MD" || badgeText == L"TXT");
    size_t maxLineLen = isDocStyle ? 160 : 36;

    std::vector<std::wstring> lines;
    std::stringstream ss(text);
    std::string line;
    while (std::getline(ss, line) && lines.size() < 18) {
        std::wstring wline;
        for (char c : line) {
            if (c == '\t') wline += L"  ";
            else if ((unsigned char)c >= 32 && (unsigned char)c <= 126) wline += (wchar_t)c;
            else if ((unsigned char)c > 126) wline += (wchar_t)(unsigned char)c;
        }
        if (wline.length() > maxLineLen) {
            wline = wline.substr(0, maxLineLen - 2) + L"..";
        }
        lines.push_back(wline);
    }

    if (lines.empty()) {
        lines.push_back(L"// Empty Document");
    }

    auto finalBmp = std::make_unique<Gdiplus::Bitmap>(targetW, targetH, PixelFormat32bppARGB);
    {
        Gdiplus::Graphics g(finalBmp.get());
        g.SetSmoothingMode(Gdiplus::SmoothingModeHighQuality);
        g.SetInterpolationMode(Gdiplus::InterpolationModeHighQualityBicubic);
        g.SetTextRenderingHint(Gdiplus::TextRenderingHintClearTypeGridFit);

        // Markdown (.md / .markdown) & plain text (.txt): clean white A4 page with black text
        if (isDocStyle) {
            g.Clear(Gdiplus::Color(255, 255, 255, 255));
            Gdiplus::FontFamily sansFont(L"Segoe UI");
            float padX = targetW * 0.10f;
            float curY = targetH * 0.08f;
            float maxW = targetW - padX * 2.0f;
            float maxY = targetH * 0.92f;

            float hFontSize = (std::max)(8.0f, targetH * 0.042f);
            float bFontSize = (std::max)(6.5f, targetH * 0.028f);
            Gdiplus::Font hFont(&sansFont, hFontSize, Gdiplus::FontStyleBold, Gdiplus::UnitPixel);
            Gdiplus::Font bFont(&sansFont, bFontSize, Gdiplus::FontStyleRegular, Gdiplus::UnitPixel);
            Gdiplus::SolidBrush blackBrush(Gdiplus::Color(255, 17, 24, 39));
            Gdiplus::SolidBrush subBrush(Gdiplus::Color(255, 55, 65, 81));

            Gdiplus::StringFormat wrapFmt;
            wrapFmt.SetTrimming(Gdiplus::StringTrimmingEllipsisWord);

            for (size_t i = 0; i < lines.size() && curY < maxY; ++i) {
                std::wstring lineStr = lines[i];
                if (lineStr.empty()) {
                    curY += targetH * 0.018f;
                    continue;
                }
                bool isHeading = (!lineStr.empty() && lineStr[0] == L'#');
                if (isHeading) {
                    size_t firstNonHash = lineStr.find_first_not_of(L"# ");
                    if (firstNonHash != std::wstring::npos) {
                        lineStr = lineStr.substr(firstNonHash);
                    }
                }
                Gdiplus::Font* f = isHeading ? &hFont : &bFont;
                Gdiplus::Brush* br = isHeading ? &blackBrush : &subBrush;

                Gdiplus::RectF layoutRect(padX, curY, maxW, maxY - curY);
                Gdiplus::RectF measured;
                g.MeasureString(lineStr.c_str(), -1, f, layoutRect, &wrapFmt, &measured);

                float drawH = (std::min)(measured.Height + 2.0f, maxY - curY);
                g.DrawString(lineStr.c_str(), -1, f, Gdiplus::RectF(padX, curY, maxW, drawH), &wrapFmt, br);
                curY += drawH + (isHeading ? targetH * 0.020f : targetH * 0.010f);
            }

            Gdiplus::Pen borderPen(Gdiplus::Color(255, 210, 214, 224), 1.0f);
            g.DrawRectangle(&borderPen, 0, 0, targetW - 1, targetH - 1);
        } else {
        // 1. Clean Light Editor Sheet Background (great on both Windows Light & Dark themes)
        g.Clear(Gdiplus::Color(255, 248, 249, 252)); // #F8F9FC

        // 2. Title Header Bar with Extension Badge
        float headerH = targetH * 0.13f;
        Gdiplus::SolidBrush headerBg(Gdiplus::Color(255, 238, 240, 247)); // #EEF0F7
        g.FillRectangle(&headerBg, 0.0f, 0.0f, (float)targetW, headerH);

        Gdiplus::Color badgeColor = GetBadgeColor(badgeText);
        Gdiplus::Color badgeTextColor(255, 255, 255, 255);

        // Window Control Dots (red, yellow, green) on left
        float dotR = headerH * 0.12f;
        float dotY = (headerH - dotR * 2) * 0.5f;
        Gdiplus::SolidBrush dotRed(Gdiplus::Color(255, 239, 68, 68));
        Gdiplus::SolidBrush dotYellow(Gdiplus::Color(255, 234, 179, 8));
        Gdiplus::SolidBrush dotGreen(Gdiplus::Color(255, 34, 197, 94));

        float dotStartX = targetW * 0.06f;
        g.FillEllipse(&dotRed, dotStartX, dotY, dotR * 2, dotR * 2);
        g.FillEllipse(&dotYellow, dotStartX + dotR * 2.8f, dotY, dotR * 2, dotR * 2);
        g.FillEllipse(&dotGreen, dotStartX + dotR * 5.6f, dotY, dotR * 2, dotR * 2);

        // Extension Pill Badge on top right
        float pillH = headerH * 0.58f;
        float pillW = targetW * 0.34f;
        float pillX = targetW - pillW - (targetW * 0.05f);
        float pillY = (headerH - pillH) * 0.5f;

        Gdiplus::SolidBrush pillBrush(badgeColor);
        g.FillRectangle(&pillBrush, pillX, pillY, pillW, pillH);

        Gdiplus::FontFamily sansFont(L"Segoe UI");
        Gdiplus::Font badgeFont(&sansFont, pillH * 0.54f, Gdiplus::FontStyleBold, Gdiplus::UnitPixel);
        Gdiplus::SolidBrush badgeTextBrush(badgeTextColor);
        Gdiplus::StringFormat badgeFmt;
        badgeFmt.SetAlignment(Gdiplus::StringAlignmentCenter);
        badgeFmt.SetLineAlignment(Gdiplus::StringAlignmentCenter);
        Gdiplus::RectF pillRect(pillX, pillY, pillW, pillH);
        g.DrawString(badgeText.c_str(), -1, &badgeFont, pillRect, &badgeFmt, &badgeTextBrush);

        // Header separator line
        Gdiplus::Pen sepPen(Gdiplus::Color(255, 216, 220, 232), 1.0f);
        g.DrawLine(&sepPen, 0.0f, headerH, (float)targetW, headerH);

        // 3. Code Gutter & Colorful Syntax Highlighted Lines
        float bodyY = headerH + (targetH * 0.025f);
        float bodyH = targetH - headerH - (targetH * 0.04f);
        float gutterW = targetW * 0.14f;

        // Gutter line
        g.DrawLine(&sepPen, gutterW, headerH, gutterW, (float)targetH);

        Gdiplus::FontFamily monoFont(L"Consolas");
        float fontSize = (std::min)(12.5f, (bodyH / 16.0f) * 0.78f);
        Gdiplus::Font codeFont(&monoFont, fontSize, Gdiplus::FontStyleRegular, Gdiplus::UnitPixel);

        Gdiplus::SolidBrush gutterTextBrush(Gdiplus::Color(255, 148, 163, 184));  // #94A3B8
        Gdiplus::SolidBrush defaultTextBrush(Gdiplus::Color(255, 30, 41, 59));    // #1E293B
        Gdiplus::SolidBrush keyBrush(Gdiplus::Color(255, 180, 83, 9));            // #B45309 Amber
        Gdiplus::SolidBrush stringBrush(Gdiplus::Color(255, 5, 150, 105));        // #059669 Emerald
        Gdiplus::SolidBrush tagBrush(Gdiplus::Color(255, 2, 132, 199));           // #0284C7 Sky Blue
        Gdiplus::SolidBrush keywordBrush(Gdiplus::Color(255, 124, 58, 237));      // #7C3AED Violet
        Gdiplus::SolidBrush commentBrush(Gdiplus::Color(255, 100, 116, 139));     // #64748B Slate

        float lineHeight = bodyH / 16.0f;
        float codeX = gutterW + targetW * 0.03f;
        float maxCodeW = (targetW - (targetW * 0.03f)) - codeX;
        if (maxCodeW < 10.0f) maxCodeW = 10.0f;

        Gdiplus::StringFormat codeFmt;
        codeFmt.SetFormatFlags(Gdiplus::StringFormatFlagsNoWrap);
        codeFmt.SetTrimming(Gdiplus::StringTrimmingEllipsisCharacter);

        Gdiplus::RectF clipRect(gutterW + 1.0f, bodyY, targetW - gutterW - 2.0f, bodyH);
        g.SetClip(clipRect);

        for (size_t i = 0; i < lines.size() && i < 16; ++i) {
            float y = bodyY + i * lineHeight;

            wchar_t lineNumStr[8] = {0};
            swprintf_s(lineNumStr, L"%02d", (int)(i + 1));
            g.DrawString(lineNumStr, -1, &codeFont, Gdiplus::PointF(targetW * 0.025f, y), &gutterTextBrush);

            const std::wstring& curLine = lines[i];
            Gdiplus::Brush* lineBrush = &defaultTextBrush;

            // Universal colorful syntax highlighting across languages
            if (curLine.find(L"//") != std::wstring::npos ||
                curLine.find(L"/*") != std::wstring::npos ||
                curLine.find(L"-- ") != std::wstring::npos) {
                lineBrush = &commentBrush;
            } else if (badgeText == L"JSON" || badgeText == L"YAML" || badgeText == L"YML") {
                if (curLine.find(L"\":") != std::wstring::npos || curLine.find(L":") != std::wstring::npos) {
                    lineBrush = &keyBrush;
                } else if (curLine.find(L"\"") != std::wstring::npos || curLine.find(L"'") != std::wstring::npos) {
                    lineBrush = &stringBrush;
                }
            } else if (badgeText == L"MD") {
                if (curLine.rfind(L"#", 0) == 0) lineBrush = &keywordBrush;
                else if (curLine.rfind(L"-", 0) == 0 || curLine.rfind(L"*", 0) == 0) lineBrush = &stringBrush;
                else if (curLine.find(L"`") != std::wstring::npos) lineBrush = &tagBrush;
            } else if (badgeText == L"CSS" || badgeText == L"SCSS" || badgeText == L"LESS") {
                if (curLine.find(L"{") != std::wstring::npos || curLine.find(L"}") != std::wstring::npos) lineBrush = &tagBrush;
                else if (curLine.find(L":") != std::wstring::npos) lineBrush = &keyBrush;
            } else if (curLine.find(L"import ") != std::wstring::npos ||
                       curLine.find(L"export ") != std::wstring::npos ||
                       curLine.find(L"const ") != std::wstring::npos ||
                       curLine.find(L"let ") != std::wstring::npos ||
                       curLine.find(L"var ") != std::wstring::npos ||
                       curLine.find(L"function") != std::wstring::npos ||
                       curLine.find(L"class ") != std::wstring::npos ||
                       curLine.find(L"def ") != std::wstring::npos ||
                       curLine.find(L"return") != std::wstring::npos ||
                       curLine.find(L"#include") != std::wstring::npos ||
                       curLine.find(L"SELECT ") != std::wstring::npos) {
                lineBrush = &keywordBrush;
            } else if (curLine.find(L"\"") != std::wstring::npos || curLine.find(L"'") != std::wstring::npos) {
                lineBrush = &stringBrush;
            } else if (curLine.find(L"<") != std::wstring::npos && curLine.find(L">") != std::wstring::npos) {
                lineBrush = &tagBrush;
            } else if (curLine.rfind(L"#", 0) == 0) {
                lineBrush = &commentBrush;
            }

            Gdiplus::RectF lineRect(codeX, y, maxCodeW, lineHeight);
            g.DrawString(curLine.c_str(), -1, &codeFont, lineRect, &codeFmt, lineBrush);
        }

        g.ResetClip();

        // Subtle outer border
        Gdiplus::Pen borderPen(Gdiplus::Color(255, 210, 214, 224), 1.0f);
        g.DrawRectangle(&borderPen, 0, 0, targetW - 1, targetH - 1);
        }
    }

    res.hBitmap = GdiplusBitmapToHBitmap(finalBmp.get(), targetW, targetH);
    res.success = (res.hBitmap != nullptr);
    return res;
}

CodeThumbnailResult CodeRenderer::RenderSample(const std::wstring& format, UINT cx) {
    std::string sampleText;
    std::wstring ext;

    if (format == L"json") {
        ext = L".json";
        sampleText = "{\n  \"name\": \"PreviewIcon\",\n  \"version\": \"1.0.0\",\n  \"theme\": \"kinetic\",\n  \"active\": true,\n  \"modules\": [\n    \"pdf\",\n    \"video\",\n    \"audio\"\n  ]\n}";
    } else if (format == L"md" || format == L"markdown") {
        ext = L".md";
        sampleText = "# PreviewIcon Shell\n\nHigh-performance native thumbnail provider.\n\n- Zero-lag caching\n- Brutalist kinetic UI\n- Full format coverage\n\n```shell\n$ preview_icon --active\n```";
    } else if (format == L"html") {
        ext = L".html";
        sampleText = "<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n  <title>PreviewIcon</title>\n  <link rel=\"stylesheet\" href=\"style.css\">\n</head>\n<body>\n  <div id=\"root\"></div>\n</body>\n</html>";
    } else if (format == L"css") {
        ext = L".css";
        sampleText = ":root {\n  --accent: #DFE104;\n  --background: #09090B;\n  --foreground: #FAFAFA;\n}\n\n.card {\n  border: 2px solid #3F3F46;\n  background: var(--background);\n}";
    } else {
        // JavaScript / TypeScript default
        ext = L".js";
        sampleText = "import { ShellService } from './shell';\n\nexport const initializeProvider = () => {\n  const status = ShellService.getStatus();\n  console.log('Online', status);\n  return status.active;\n};";
    }

    return RenderFromMemory((const BYTE*)sampleText.data(), sampleText.length(), ext, cx);
}
