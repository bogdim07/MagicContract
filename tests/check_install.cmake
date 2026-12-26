# Instalarea trebuie să pună executabilul și clauzele (share/MagiContract/templates).
# Pe Linux trebuie să pună și fișierul .desktop și, dacă există, pictograma.
# Pe Windows, Qt trebuie să fi pus DLL-urile, bin/qt.conf și pluginul de platformă.
# Variabile: BUILD_DIR (folderul de build), PREFIX (unde se instalează), HAS_ICON (ON sau OFF).
execute_process(COMMAND ${CMAKE_COMMAND} --install ${BUILD_DIR} --prefix ${PREFIX}
                RESULT_VARIABLE result
                OUTPUT_QUIET
                ERROR_VARIABLE err)
if(NOT result EQUAL 0)
    message(FATAL_ERROR "cmake --install a eșuat: ${err}")
endif()

set(expected bin/MagiContract share/MagiContract/templates/00_antet.txt)
if(CMAKE_HOST_WIN32)
    set(expected bin/MagiContract.exe bin/qt.conf share/MagiContract/templates/00_antet.txt
        share/qt6/plugins/platforms/qwindows.dll
        bin/libstdc++-6.dll bin/libgcc_s_seh-1.dll bin/libwinpthread-1.dll)
else()
    list(APPEND expected share/applications/magicontract.desktop)
endif()
if(HAS_ICON)
    list(APPEND expected share/MagiContract/icons/taskbar_icon_32.png share/MagiContract/icons/magicontract.png)
endif()
foreach(file IN LISTS expected)
    if(NOT EXISTS "${PREFIX}/${file}")
        message(FATAL_ERROR "Lipsește ${file} după instalare.")
    endif()
endforeach()
if(HAS_ICON AND NOT CMAKE_HOST_WIN32 AND NOT EXISTS "${PREFIX}/share/icons/hicolor/256x256/apps/magicontract.png")
    message(FATAL_ERROR "Lipsește pictograma după instalare.")
endif()
