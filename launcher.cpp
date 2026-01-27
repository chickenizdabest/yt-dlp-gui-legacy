#include <windows.h>
#include <string>

int WINAPI WinMain(HINSTANCE hInstance, HINSTANCE hPrevInstance,
                   LPSTR lpCmdLine, int nCmdShow) {

    char exePath[MAX_PATH];
    GetModuleFileName(NULL, exePath, MAX_PATH);

    std::string dir(exePath);
    dir = dir.substr(0, dir.find_last_of("\\/"));

    std::string cmd = "\"" + dir + "\\AutoIt3.exe\" \"" + dir + "\\yt-dlp-gui.a3x\"";

    STARTUPINFO si = { sizeof(si) };
    PROCESS_INFORMATION pi;
    ZeroMemory(&pi, sizeof(pi));

    if (CreateProcess(NULL, (LPSTR)cmd.c_str(),
                      NULL, NULL, FALSE, 0, NULL, NULL, &si, &pi)) {
        CloseHandle(pi.hProcess);
        CloseHandle(pi.hThread);
    }

    return 0;
}
