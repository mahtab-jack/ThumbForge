#pragma once

#include "Common.h"

struct ImageThumbnailResult {
    bool success = false;
    HBITMAP hBitmap = nullptr;
    int width = 0;
    int height = 0;
    WTS_ALPHATYPE alphaType = WTSAT_RGB;
};

class ImageRenderer {
public:
    static bool IsSupportedExtension(const std::wstring& ext);
    static ImageThumbnailResult RenderThumbnail(const std::wstring& filePath, UINT cx);

private:
    static bool ExtractWithFFmpeg(const std::wstring& ffmpegPath, const std::wstring& filePath, std::vector<BYTE>& outBmpData);
    static HBITMAP GdiplusBitmapToHBitmap(Gdiplus::Bitmap* pBmp, int width, int height);
};
