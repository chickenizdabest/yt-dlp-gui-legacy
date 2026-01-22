#include <ButtonConstants.au3>
#include <EditConstants.au3>
#include <GUIConstantsEx.au3>
#include <StaticConstants.au3>
#include <WindowsConstants.au3>
#include <MsgBoxConstants.au3>
#include <AutoItConstants.au3>

$mainMenu = GUICreate("YouTube Downloader", 600, 725, 205, 193)
GUISetFont(12, 400, 0, "Cascadia Mono")

$banner = GUICtrlCreatePic(@TempDir & "\ytdlpguibanner.jpg", 0, 0, 600, 200)


$downloadTitle = GUICtrlCreateLabel("Nhập đường dẫn video tại đây:", 52, 453, 497, 43)
GUICtrlSetFont(-1, 22, 800, 0, "Cascadia Mono")
$linkInput = GUICtrlCreateInput("", 30, 500, 545, 29)
$downloadBtn = GUICtrlCreateButton("Tải xuống", 328, 552, 249, 65)


$manualGroup = GUICtrlCreateGroup("Hướng dẫn", 25, 320, 550, 126)
$manual1 = GUICtrlCreateLabel("1. Chọn nơi lưu Video", 40, 344, 172, 21)
GUICtrlSetFont(-1, 10, 400, 0, "Cascadia Mono Light")
$manual2 = GUICtrlCreateLabel("2. Sao chép đường dẫn Video YouTube sau dó dán vào ô bên dưới", 40, 368, 492, 21)
GUICtrlSetFont(-1, 10, 400, 0, "Cascadia Mono Light")
$manual3 = GUICtrlCreateLabel("3. Chọn chế độ tải xuống và bấm nút Tải xuống", 40, 392, 500, 21)
GUICtrlSetFont(-1, 10, 400, 0, "Cascadia Mono Light")
$manual4 = GUICtrlCreateLabel("4. Ðợi quá trình tải xuống hoàn tất :D", 40, 416, 308, 21)
GUICtrlSetFont(-1, 10, 400, 0, "Cascadia Mono Light")
GUICtrlCreateGroup("", -99, -99, 1, 1)


$dirTitle = GUICtrlCreateLabel("Nơi lưu Video - Audio tải xuống:", 24, 216, 300, 25)
$downloadDir = @ScriptDir
$dir = GUICtrlCreateLabel($downloadDir, 40, 248, 600, 25)
GUICtrlSetFont(-1, 12, 400, 0, "Cascadia Mono Light")
$dirBrowseBtn = GUICtrlCreateButton("Chọn nơi lưu khác", 392, 280, 185, 33)
$dirOpenBtn = GUICtrlCreateButton("Mở thư mục lưu", 240, 280, 145, 33)


$copyright = GUICtrlCreateLabel("© Lê Ngọc Minh - 2025", 400, 696, 193, 21)
GUICtrlSetFont(-1, 10, 400, 0, "Cascadia Mono ExtraLight")
$version = GUICtrlCreateLabel("YouTube Downloader GUI - 1.0.0.5", 8, 696, 350, 21)
GUICtrlSetFont(-1, 10, 400, 0, "Cascadia Mono ExtraLight")

$progressBar = GUICtrlCreateProgress(100, 632, 401, 30)
$progressLine = GUICtrlCreateLabel("", 25, 664, 550, 25)

$aboutBtn = GUICtrlCreateButton("ⓘ", 544, 216, 30, 30)
$changelogBtn = GUICtrlCreateButton("🗏", 514, 216, 30, 30)

$downloadMode = GUICtrlCreateGroup("Chế độ tải xuống", 24, 544, 297, 73)
$downloadMode1 = GUICtrlCreateRadio("Video", 48, 579, 65, 17)
$downloadMode2 = GUICtrlCreateRadio("Audio", 221, 579, 65, 17)

Global $dirEmpty = 0
Global $hasError = 0
Global $progressPercent
GUISetState(@SW_SHOW)



While 1
	If StringInStr(@ScriptDir, " ") Then
		MsgBox($MB_ICONERROR, "Tên thư mục có chứa khoảng trắng", "Tên thư mục chứa công cụ có chứa khoảng trắng (dấu cách, space), chương trình không thể hoạt động, vui lòng di chuyển thư mục YTDownloader sang thư mục không chứa khoảng trắng trong tên!" & @CRLF & @CRLF & "P/S: Xin lỗi nha, t cũng không biết fix lỗi này như nào T.T")
		Exit
	EndIf
	$nMsg = GUIGetMsg()
	Switch $nMsg
		Case $GUI_EVENT_CLOSE
			Exit
		Case $dirBrowseBtn
			$downloadDir = FileSelectFolder("Chọn thư mục lưu Video-Audio tải xuống...", $downloadDir)
			If @error = 1 Then
				$dirEmpty = 1
			Else
				$dirEmpty = 0
			EndIf
			GUICtrlSetData($dir, $downloadDir)
		Case $dirOpenBtn
			If $dirEmpty = 1 Then
				MsgBox($MB_ICONWARNING, "Có lỗi xảy ra", "Bạn chưa chọn nơi lưu Video-Audio tải xuống!")
			Else
				ShellExecute($downloadDir)
			EndIf
		Case $aboutBtn
			$about = FileRead(@TempDir & "\about.md")
			MsgBox($MB_ICONINFORMATION, "Giới thiệu", $about)
		Case $changelogBtn
			$changelog = FileRead(@TempDir & "\changelog.md")
			MsgBox($MB_ICONINFORMATION, "Changelog", $changelog)
		Case $downloadBtn
			If $dirEmpty = 1 Then
				$downloadDir = @ScriptDir
				MsgBox($MB_ICONINFORMATION, "Thông báo", "Bạn chưa chọn nơi lưu Video-Audio tải xuống! Video-Audio sẽ được lưu tại: " & $downloadDir)
				GUICtrlSetData($dir, $downloadDir)
				$dirEmpty = 0
			EndIf
			$link = GUICtrlRead($linkInput)
			If $link <> "" Then
				If BitAND(GUICtrlRead($downloadMode1), $GUI_CHECKED) = $GUI_CHECKED Then
					_ytdlp($downloadDir, $link)
				ElseIf BitAND(GUICtrlRead($downloadMode2), $GUI_CHECKED) = $GUI_CHECKED Then
					_ytdlpaudio($downloadDir, $link)
				Else
					MsgBox($MB_ICONWARNING, "Có lỗi xảy ra", "Bạn chưa chọn chế độ tải xuống!")
				EndIf
			Else
				MsgBox($MB_ICONWARNING, "Có lỗi xảy ra", "Bạn chưa nhập đường dẫn Video!")
			EndIf
			GUICtrlSetData($progressBar, 0)
	EndSwitch
WEnd

Func _getExitCode($processID)
	Local $handleProcess = DllCall("kernel32.dll", "handle", "OpenProcess", "int", 0x0400, "int", 0, "int", $processID)[0]
	Local $getExitCode = DllCall("kernel32.dll", "int", "GetExitCodeProcess", "handle", $handleProcess, "int*", 0)
	Local $exitCode = $getExitCode[2]
	Return $exitCode
EndFunc

Func _ytdlp($path, $link)
	Local $cmd = @ComSpec & ' /k ' & @ScriptDir & '\yt-dlp.exe -f "bv*+ba/b" --no-playlist --newline --cookies cookies.txt --merge-output-format mp4 "' & $link & '" -P "' & $path & '"'
	Local $pID = Run($cmd, @ScriptDir, @SW_HIDE, $STDOUT_CHILD + $STDERR_MERGED);
	While ProcessExists($pID)
		Local $buffer = ""
		Local $lastLine = ""
		$consoleReadChunk = StdoutRead($pID)
		If @error Then
			Sleep(10)
			ContinueLoop
		EndIf
		If $consoleReadChunk <> "" Then
			$buffer &= $consoleReadChunk ; Chèn chunk đã đọc được vào biến tạm
			$buffer = StringReplace($buffer, @CRLF, @LF) ; Chuẩn hoá hết các kí tự xuống dòng về @LF
			Local $lines = StringSplit($buffer, @LF, 1) ; Tách biến tạm ra thành từng dòng
			If $lines[0] > 1 Then ; Nếu có nhiều hơn 1 dòng trong biến tạm
				$lastLine = $lines[$lines[0]-1] ; Lấy dòng hoàn chỉnh cuối cùng trong biến tạm
				GUICtrlSetData($progressLine, $lastLine)
				$buffer = $lines[$lines[0]] ; Ghi đè biến tạm bằng dòng cuối cùng chưa hoàn chỉnh
				If StringInStr($lastLine, "ERROR:") Then
					$hasError = 1
					MsgBox($MB_ICONERROR, "Có lỗi xảy ra", "Mã lỗi chi tiết:" & @CRLF & $lastLine)
				EndIf
				$progressPercent = StringRegExp($lastLine, "(\d+\.?\d*)%", 1)
				If Not @error Then
					GUICtrlSetData($progressBar, $progressPercent[0]) ; Track phần trăm trong dòng cuối cùng
				EndIf
			EndIf
		EndIf
	WEnd

	Local $exitCode = _getExitCode($pID)
	If $exitCode <> 0 and $hasError = 0 Then
		MsgBox($MB_ICONERROR, "Có lỗi xảy ra", "Mã lỗi chi tiết:" & @CRLF & $lastLine)
	EndIf
	If $exitCode = 0 and $hasError = 0 Then
		MsgBox($MB_OK, "Tải xuống hoàn tất", "Tải xuống hoàn tất. Video đã được lưu vào:" & @CRLF & $downloadDir)
	EndIf

	$hasError = 0

EndFunc

Func _ytdlpaudio($path, $link)
	Local $cmd = @ComSpec & ' /k ' & @ScriptDir & '\yt-dlp.exe -f bestaudio --extract-audio --audio-format mp3 --audio-quality 0 --no-playlist --cookies cookies.txt "' & $link & '" -P "' & $path & '"'
	Local $pID = Run($cmd, @ScriptDir, @SW_HIDE, $STDOUT_CHILD + $STDERR_MERGED);
	While ProcessExists($pID)
		Local $buffer = ""
		Local $lastLine = ""
		$consoleReadChunk = StdoutRead($pID)
		If @error Then
			Sleep(10)
			ContinueLoop
		EndIf
		If $consoleReadChunk <> "" Then
			$buffer &= $consoleReadChunk ; Chèn chunk đã đọc được vào biến tạm
			$buffer = StringReplace($buffer, @CRLF, @LF) ; Chuẩn hoá hết các kí tự xuống dòng về @LF
			Local $lines = StringSplit($buffer, @LF, 1) ; Tách biến tạm ra thành từng dòng
			If $lines[0] > 1 Then ; Nếu có nhiều hơn 1 dòng trong biến tạm
				$lastLine = $lines[$lines[0]-1] ; Lấy dòng hoàn chỉnh cuối cùng trong biến tạm
				GUICtrlSetData($progressLine, $lastLine)
				$buffer = $lines[$lines[0]] ; Ghi đè biến tạm bằng dòng cuối cùng chưa hoàn chỉnh
				If StringInStr($lastLine, "ERROR:") Then
					$hasError = 1
					MsgBox($MB_ICONERROR, "Có lỗi xảy ra", "Mã lỗi chi tiết:" & @CRLF & $lastLine)
				EndIf
				$progressPercent = StringRegExp($lastLine, "(\d+\.?\d*)%", 1)
				If Not @error Then
					GUICtrlSetData($progressBar, $progressPercent[0]) ; Track phần trăm trong dòng cuối cùng
				EndIf
			EndIf
		EndIf
	WEnd

	Local $exitCode = _getExitCode($pID)
	If $exitCode <> 0 and $hasError = 0 Then
		MsgBox($MB_ICONERROR, "Có lỗi xảy ra", "Mã lỗi chi tiết:" & @CRLF & $lastLine)
	EndIf
	If $exitCode = 0 and $hasError = 0 Then
		MsgBox($MB_OK, "Tải xuống hoàn tất", "Tải xuống hoàn tất. Audio đã được lưu vào:" & @CRLF & $downloadDir)
	EndIf

	$hasError = 0

EndFunc


