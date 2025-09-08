@echo off
set SOURCE=d:\dev\chromium\src\out\Release\
set TARGET=D:\projects\bomzh\Win32\Debug\chrome

:: Создаем целевую директорию, если она не существует
mkdir "%TARGET%" 2>nul

:: Копируем основные файлы
copy "%SOURCE%\chrome.exe" "%TARGET%\"
copy "%SOURCE%\chrome.dll" "%TARGET%\"
copy "%SOURCE%\chrome_elf.dll" "%TARGET%\"
copy "%SOURCE%\chrome_wer.dll" "%TARGET%\"

:: Копируем системные библиотеки
copy "%SOURCE%\msvcp140.dll" "%TARGET%\"
copy "%SOURCE%\vccorlib140.dll" "%TARGET%\"
copy "%SOURCE%\vcruntime140.dll" "%TARGET%\"
copy "%SOURCE%\vcruntime140_1.dll" "%TARGET%\"

:: Копируем графические библиотеки
copy "%SOURCE%\d3dcompiler_47.dll" "%TARGET%\"
copy "%SOURCE%\libEGL.dll" "%TARGET%\"
copy "%SOURCE%\libGLESv2.dll" "%TARGET%\"
copy "%SOURCE%\vulkan-1.dll" "%TARGET%\"
copy "%SOURCE%\vk_swiftshader.dll" "%TARGET%\"
copy "%SOURCE%\VkICD_mock_icd.dll" "%TARGET%\"
copy "%SOURCE%\VkLayer_khronos_validation.dll" "%TARGET%\"

:: Копируем ресурсные файлы
copy "%SOURCE%\chrome_100_percent.pak" "%TARGET%\"
copy "%SOURCE%\chrome_200_percent.pak" "%TARGET%\"
copy "%SOURCE%\resources.pak" "%TARGET%\"
copy "%SOURCE%\icudtl.dat" "%TARGET%\"
copy "%SOURCE%\snapshot_blob.bin" "%TARGET%\"
copy "%SOURCE%\v8_context_snapshot.bin" "%TARGET%\"

:: Копируем манифесты и конфигурации
copy "%SOURCE%\*.manifest" "%TARGET%\"
copy "%SOURCE%\chrome.VisualElementsManifest.xml" "%TARGET%\"
copy "%SOURCE%\*.json" "%TARGET%\"

:: Копируем папку с локализациями
xcopy /E /I /Y "%SOURCE%\locales" "%TARGET%\locales"

echo Копирование завершено
pause