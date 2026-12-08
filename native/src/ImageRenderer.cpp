#include "ImageRenderer.h"
#include "VideoRenderer.h"
#include <shlwapi.h>
#include <algorithm>
#include <vector>
#include <memory>

#pragma comment(lib, "shlwapi.lib")
#pragma comment(lib, "gdiplus.lib")

bool ImageRenderer::IsSupportedExtension(const std::wstring& ext) {
    std::wstring lowerExt = ext;
    std::transform(lowerExt.begin(), lowerExt.end(), lowerExt.begin(), ::towlower);
    for (const auto& supp : kSupportedImageExtensions) {
        if (lowerExt == supp) return true;
    }
    return false;
}

bool ImageRenderer::ExtractWithFFmpeg(const std::wstring& ffmpegPath, const std::wstring& filePath, std::vector<BYTE>& outBmpData) {
    outBmpData.clear();
    if (ffmpegPath.empty() || filePath.empty()) return false;

    HANDLE hReadPipe = nullptr;
    HANDLE hWritePipe = nullptr;

    SECURITY_ATTRIBUTES sa;
    sa.nLength = sizeof(SECURITY_ATTRIBUTES);
    sa.bInheritHandle = TRUE;
    sa.lpSecurityDescriptor = nullptr;

    if (!CreatePipe(&hReadPipe, &hWritePipe, &sa, 0)) {
        return false;
    }
    SetHandleInformation(hReadPipe, HANDLE_FLAG_INHERIT, 0);

    std::wstring cmdLine = L"\"" + ffmpegPath + L"\" -y -i \"" + filePath + L"\" -vcodec bmp -frames:v 1 -f image2pipe pipe:1";

    STARTUPINFOW si = {0};
    si.cb = sizeof(STARTUPINFOW);
    si.dwFlags = STARTF_USESHOWWINDOW | STARTF_USESTDHANDLES;
    si.wShowWindow = SW_HIDE;
    si.hStdOutput = hWritePipe;
    si.hStdError = nullptr;
    si.hStdInput = nullptr;

    PROCESS_INFORMATION pi = {0};
    std::vector<wchar_t> cmdBuf(cmdLine.begin(), cmdLine.end());
    cmdBuf.push_back(L'\0');

    BOOL created = CreateProcessW(
        nullptr,
        cmdBuf.data(),
        nullptr,
        nullptr,
        TRUE,
        CREATE_NO_WINDOW,
        nullptr,
        nullptr,
        &si,
        &pi
    );

    CloseHandle(hWritePipe);

    if (!created) {
        CloseHandle(hReadPipe);
        return false;
    }

    BYTE buffer[32768];
    DWORD bytesRead = 0;
    while (ReadFile(hReadPipe, buffer, sizeof(buffer), &bytesRead, nullptr) && bytesRead > 0) {
        outBmpData.insert(outBmpData.end(), buffer, buffer + bytesRead);
    }

    CloseHandle(hReadPipe);
    WaitForSingleObject(pi.hProcess, 5000);
    CloseHandle(pi.hProcess);
    CloseHandle(pi.hThread);

    return !outBmpData.empty();
}

HBITMAP ImageRenderer::GdiplusBitmapToHBitmap(Gdiplus::Bitmap* pBmp, int width, int height) {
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

ImageThumbnailResult ImageRenderer::RenderThumbnail(const std::wstring& filePath, UINT cx) {
    ImageThumbnailResult res;
    int maxDim = (int)cx;
    if (maxDim < 48) maxDim = 48;
    if (maxDim > 1024) maxDim = 1024;

    std::wstring ffmpegPath = VideoRenderer::GetFFmpegPath();
    std::vector<BYTE> bmpBytes;
    if (!ExtractWithFFmpeg(ffmpegPath, filePath, bmpBytes) || bmpBytes.size() < sizeof(BITMAPFILEHEADER)) {
        return res;
    }

    IStream* pStream = SHCreateMemStream(bmpBytes.data(), (UINT)bmpBytes.size());
    if (!pStream) return res;

    std::unique_ptr<Gdiplus::Bitmap> pSrcBmp(Gdiplus::Bitmap::FromStream(pStream));
    pStream->Release();

    if (!pSrcBmp || pSrcBmp->GetLastStatus() != Gdiplus::Ok) {
        return res;
    }

    UINT srcW = pSrcBmp->GetWidth();
    UINT srcH = pSrcBmp->GetHeight();
    if (srcW == 0 || srcH == 0) return res;

    double scale = (std::min)((double)maxDim / (double)srcW, (double)maxDim / (double)srcH);
    int targetW = (std::max)(1, (int)(srcW * scale));
    int targetH = (std::max)(1, (int)(srcH * scale));

    res.width = targetW;
    res.height = targetH;
    res.alphaType = WTSAT_RGB;

    auto finalBmp = std::make_unique<Gdiplus::Bitmap>(targetW, targetH, PixelFormat32bppARGB);
    {
        Gdiplus::Graphics g(finalBmp.get());
        g.SetSmoothingMode(Gdiplus::SmoothingModeHighQuality);
        g.SetInterpolationMode(Gdiplus::InterpolationModeHighQualityBicubic);
        g.SetPixelOffsetMode(Gdiplus::PixelOffsetModeHalf);

        Gdiplus::ImageAttributes imgAttr;
        imgAttr.SetWrapMode(Gdiplus::WrapModeTileFlipXY);
        g.DrawImage(
            pSrcBmp.get(),
            Gdiplus::Rect(0, 0, targetW, targetH),
            0,
            0,
            (int)srcW,
            (int)srcH,
            Gdiplus::UnitPixel,
            &imgAttr
        );
    }

    res.hBitmap = GdiplusBitmapToHBitmap(finalBmp.get(), targetW, targetH);
    res.success = (res.hBitmap != nullptr);
    return res;
}
