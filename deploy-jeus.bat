@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

:: ====================================================
::   HR-11 Build & Deploy Script
::   Ho tro: Tomcat 10.x (khuyen nghi cho production)
::   Build = npm run build (Angular) + mvn package (Spring Boot)
::   Dung exploded-war (target/exploded-war) - da co san Angular ben trong
::   (WEB-INF/classes/static/ng-app), KHONG can cai Node.js tren server.
::
::   Cach dung:
::     deploy-jeus.bat               -> Build (Angular + Maven), khong deploy
::     deploy-jeus.bat tomcat        -> Build + deploy len Tomcat 10.x (may hien tai)
::                                       TOMCAT_RUN_MODE=service : Windows Service (production,
::                                                                 can chay cmd "Run as administrator")
::                                       TOMCAT_RUN_MODE=console : cua so console (dev/test)
::     deploy-jeus.bat jeus          -> Build + copy sang thu muc JEUS
::                                       LUU Y: JEUS 8.5 (Java EE 7, javax, JDK 8) KHONG chay duoc
::                                       Spring Boot 3 / Jakarta EE 10 / Java 21 cua du an nay.
:: ====================================================



:: ====================================================
::   [CAU HINH] - SUA CAC GIA TRI NAY TRUOC KHI DUNG
::   Luu y: gia tri KHONG duoc chua ky tu ! % ^ & (loi cu phap batch)
::          va ; # (dau phan cach bien moi truong cua Windows Service).
:: ====================================================

:: --- JDK 21 ---
set JAVA_HOME_JDK21=C:\Program Files\Java\jdk-21.0.10

:: --- Database ---
set DB_URL=jdbc:oracle:thin:@//10.42.200.55:1526/HTSVHR
set DB_USERNAME=HTSV_HR
set DB_PASSWORD=`1q2w3a4s
set PHOTO_UPLOAD_PATH=D:/source/VHR/HTSV_HR/resources/photo/HTSV
set SESSION_COOKIE_SECURE=false

:: --- Tomcat 10.x ---
set TOMCAT_HOME=C:\apache-tomcat-10.1.55
:: ROOT = chay o context "/" (Angular build voi base href "/")
set TOMCAT_APP_NAME=ROOT
:: Port HTTP - phai trung voi <Connector port> trong %TOMCAT_HOME%\conf\server.xml (script co kiem tra)
set TOMCAT_HTTP_PORT=8086
:: service = Windows Service (production) ; console = cua so console (dev/test)
set TOMCAT_RUN_MODE=service
set TOMCAT_SERVICE_NAME=HR11Tomcat
set TOMCAT_SERVICE_DISPLAY=HR-11 Tomcat
:: Heap JVM (MB). Server 1000 nguoi dung: 2048 / 4096 (export Excel lon ton RAM)
set TOMCAT_JVM_MS=2048
set TOMCAT_JVM_MX=4096
:: Spring profile: prod = log muc WARN/INFO, tat log SQL cua MyBatis
set SPRING_PROFILE=prod
:: Muc log SQL (SqlOnlyInterceptor): WARN = tat log SQL (production), INFO = ghi moi cau SQL (debug)
set SQL_LOG_LEVEL=WARN
:: Muc log hien ra man hinh cmd (console). File logs\hr-application.log van ghi muc INFO.
set CONSOLE_LOG_LEVEL=WARN
:: JVM option bo sung (cach nhau bang dau cach, KHONG dung dau ;) - ap dung cho ca console va service.
:: user.language/country=en/US: giu Locale mac dinh nhu setenv.bat cu tren server (anh huong i18n/dinh dang).
:: https.protocols=TLSv1.2: ket noi SOAP Cleverse.
set EXTRA_JAVA_OPTS=-Dsun.jnu.encoding=UTF-8 -Duser.language=en -Duser.country=US -Dhttps.protocols=TLSv1.2
:: So ban backup webapps giu lai de rollback
set TOMCAT_BACKUP_KEEP=3
:: So ngay giu log trong %TOMCAT_HOME%\logs (xoa tu dong hang ngay luc 02:00)
set LOG_KEEP_DAYS=30
:: Thoi gian toi da (giay) cho ung dung khoi dong xong (health check)
set HEALTH_TIMEOUT_SEC=300

:: --- JEUS 8.5 ---
set JEUS_HOME=D:\JEUS
set JEUS_APP_NAME=HR-11
set JEUS_CONTEXT_PATH=/HR-11
set JEUS_SERVER_HOST=localhost
set JEUS_ADMIN_PORT=9736
set JEUS_SERVER_NAME=server1

:: ====================================================
::   [NOI DUNG SCRIPT] - KHONG SUA TU DAY TROL XUONG
:: ====================================================

set PROJECT_DIR=%~dp0
set MVN=%PROJECT_DIR%mvnw.cmd
set WAR_FILE=%PROJECT_DIR%target\HR-11.war
set EXPLODED_WAR=%PROJECT_DIR%target\exploded-war
set DEPLOY_MODE=%~1
if "%DEPLOY_MODE%"=="" set DEPLOY_MODE=build

echo.
echo  ================================================
echo    HR-11 Build ^& Deploy  [%DEPLOY_MODE%]
echo  ================================================
echo.

:: Kiem tra tham so hop le
if /i "%DEPLOY_MODE%"=="build"  goto :CHECK_JDK
if /i "%DEPLOY_MODE%"=="tomcat" goto :CHECK_TOMCAT_MODE
if /i "%DEPLOY_MODE%"=="jeus"   goto :CHECK_JDK

echo  [LOI] Tham so khong hop le: "%~1"
echo.
echo  Cach dung:
echo    deploy-jeus.bat               -^> Chi build
echo    deploy-jeus.bat tomcat        -^> Build + deploy len Tomcat 10.x
echo    deploy-jeus.bat jeus          -^> Build + deploy len JEUS 8.5
echo.
pause
exit /b 1


:: ====================================================
::   Kiem tra truoc (che do tomcat): run mode + quyen Administrator
::   -> bao loi NGAY, khong phai doi build xong moi biet
:: ====================================================
:CHECK_TOMCAT_MODE
if /i "%TOMCAT_RUN_MODE%"=="console" goto :CHECK_JDK
if /i not "%TOMCAT_RUN_MODE%"=="service" (
    echo  [LOI] TOMCAT_RUN_MODE khong hop le: "%TOMCAT_RUN_MODE%" ^(chi nhan service / console^).
    pause
    exit /b 1
)
net session >nul 2>&1
if errorlevel 1 (
    echo  [LOI] Che do service can quyen Administrator ^(cai/khoi dong Windows Service^).
    echo        Mo cmd bang "Run as administrator" roi chay lai:  deploy-jeus.bat tomcat
    echo        Hoac dat TOMCAT_RUN_MODE=console trong phan [CAU HINH] de chay dang console.
    pause
    exit /b 1
)
goto :CHECK_JDK


:: ====================================================
::   BUOC 1: Kiem tra JDK 21
:: ====================================================
:CHECK_JDK
echo  [1/4] Kiem tra JDK 21...
if not exist "%JAVA_HOME_JDK21%\bin\java.exe" (
    echo.
    echo  [LOI] Khong tim thay JDK 21 tai:
    echo        %JAVA_HOME_JDK21%
    echo.
    echo  Sua bien JAVA_HOME_JDK21 trong phan [CAU HINH] cua file nay.
    pause
    exit /b 1
)
set JAVA_HOME=%JAVA_HOME_JDK21%
set PATH=%JAVA_HOME%\bin;%PATH%
for /f "tokens=*" %%v in ('java -version 2^>^&1') do (
    echo        %%v
    goto :JDK_DONE
)
:JDK_DONE
echo  [OK] JDK 21 san sang.
echo.


:: ====================================================
::   BUOC 2: Build Angular Frontend (frontend-ng)
:: ====================================================
:BUILD_ANGULAR
echo  [2/4] Dang build Angular frontend (frontend-ng)...
where npm >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo  [LOI] Khong tim thay npm. Can cai Node.js tren MAY BUILD nay
    echo        ^(khong can cai tren server Tomcat/JEUS^).
    pause
    exit /b 1
)

pushd "%PROJECT_DIR%frontend-ng"
if not exist "node_modules" (
    echo  -- Chua co node_modules, dang chay npm install...
    call npm install
    if !ERRORLEVEL! NEQ 0 (
        echo  [LOI] npm install that bai.
        popd
        pause
        exit /b 1
    )
)
echo  -- Dang chay npm run build...
call npm run build
if !ERRORLEVEL! NEQ 0 (
    echo  [LOI] Build Angular THAT BAI. Xem log loi o tren.
    popd
    pause
    exit /b 1
)
popd
echo  [OK] Build Angular thanh cong -^> src\main\resources\static\ng-app
echo.


:: ====================================================
::   BUOC 3: Maven Build
:: ====================================================
:BUILD
echo  [3/4] Dang build (mvn clean package -DskipTests)...
echo.

:: Xoa truoc output cu (WEB-INF/classes) va thu lai neu file dang bi khoa tam thoi
:: (app dang chay tu IDE / Tomcat, VS Code Java extension, Explorer, antivirus...) - tranh loi
:: "maven-clean-plugin: Failed to delete ...\WEB-INF\classes\static\ng-app"
set CLASSES_DIR=%PROJECT_DIR%src\main\webapp\WEB-INF\classes
set CLEAN_TRY=0
:CLEAN_CLASSES
if not exist "%CLASSES_DIR%" goto :CLEAN_CLASSES_DONE
rmdir /s /q "%CLASSES_DIR%" >nul 2>&1
if not exist "%CLASSES_DIR%" goto :CLEAN_CLASSES_DONE
set /a CLEAN_TRY+=1
if !CLEAN_TRY! GEQ 5 (
    echo.
    echo  [LOI] Khong xoa duoc: %CLASSES_DIR%
    echo        File dang bi khoa. Hay dung app dang chay ^(Hr11Application trong IDE / Tomcat^),
    echo        dong cua so Explorer dang mo thu muc nay roi chay lai.
    pause
    exit /b 1
)
echo  -- Thu muc classes dang bi khoa, thu lai lan !CLEAN_TRY!/4 sau 3 giay...
timeout /t 3 /nobreak >nul
goto :CLEAN_CLASSES
:CLEAN_CLASSES_DONE

:: Output Maven (src/main/webapp/WEB-INF/classes) trung voi output cua VS Code Java extension
:: -> IDE co the tu build/copy resource cung luc, khoa file tam thoi va lam loi
:: "maven-resources-plugin: Failed to copy full contents ...". Thu build lai toi da 3 lan.
set MVN_TRY=1
set MVN_GOALS=clean package
:MVN_BUILD
call "%MVN%" %MVN_GOALS% -DskipTests
if %ERRORLEVEL% NEQ 0 (
    if !MVN_TRY! LSS 3 (
        set /a MVN_TRY+=1
        set MVN_GOALS=package
        echo.
        echo  -- Maven build loi ^(co the do file dang bi khoa^), thu lai lan !MVN_TRY!/3 sau 5 giay...
        timeout /t 5 /nobreak >nul
        goto :MVN_BUILD
    )
    echo.
    echo  [LOI] Maven build THAT BAI. Xem log loi o tren.
    echo        Neu loi "Failed to copy/delete" lap lai: dung app dang chay ^(IDE/Tomcat^),
    echo        hoac tam tat VS Code Java auto build ^(Java: Clean/Disable Auto Build^) roi chay lai.
    pause
    exit /b 1
)
echo.
echo  [OK] Build thanh cong!
echo        WAR     : %WAR_FILE%
echo        Exploded: %EXPLODED_WAR%
echo.

if /i "%DEPLOY_MODE%"=="build"  goto :BUILD_ONLY_DONE
if /i "%DEPLOY_MODE%"=="tomcat" goto :DEPLOY_TOMCAT
if /i "%DEPLOY_MODE%"=="jeus"   goto :DEPLOY_JEUS


:: ====================================================
::   DEPLOY: TOMCAT 10.x (dung exploded-war)
::   service : cai/cap nhat Windows Service (tu khoi dong cung Windows,
::             tu restart khi loi), backup ban cu, health check sau deploy
::   console : chay catalina.bat run trong cua so console (dev/test)
:: ====================================================
:DEPLOY_TOMCAT
echo  [4/4] Deploy len Tomcat (exploded-war) - che do: %TOMCAT_RUN_MODE%
echo.

:: Kiem tra thu muc Tomcat
if not exist "%TOMCAT_HOME%\bin\catalina.bat" (
    echo  [LOI] Khong tim thay Tomcat tai: %TOMCAT_HOME%
    echo        Sua bien TOMCAT_HOME trong phan [CAU HINH] cua file nay.
    pause
    exit /b 1
)

:: Kiem tra port HTTP trong server.xml trung voi TOMCAT_HTTP_PORT
:: (lech nhau -> Tomcat chay port khac, health check that bai / URL sai)
findstr /r /c:"<Connector port=\"%TOMCAT_HTTP_PORT%\" protocol=\"HTTP/1.1\"" "%TOMCAT_HOME%\conf\server.xml" >nul
if errorlevel 1 (
    echo  [LOI] %TOMCAT_HOME%\conf\server.xml khong co Connector HTTP port="%TOMCAT_HTTP_PORT%".
    echo        Sua ^<Connector port="..." protocol="HTTP/1.1"^> trong server.xml thanh %TOMCAT_HTTP_PORT%
    echo        hoac sua TOMCAT_HTTP_PORT trong phan [CAU HINH] cho trung nhau.
    pause
    exit /b 1
)

:: Kiem tra exploded-war
if not exist "%EXPLODED_WAR%\WEB-INF" (
    echo  [LOI] Khong tim thay exploded-war: %EXPLODED_WAR%
    echo        WEB-INF khong ton tai - kiem tra lai ket qua build.
    pause
    exit /b 1
)

if /i "%TOMCAT_APP_NAME%"=="ROOT" (
    set "APP_URL=http://localhost:%TOMCAT_HTTP_PORT%/"
) else (
    set "APP_URL=http://localhost:%TOMCAT_HTTP_PORT%/%TOMCAT_APP_NAME%/"
)
set "HEALTH_URL=%APP_URL%actuator/health"

:: Ghi setenv.bat (bien moi truong cho che do console / khi chay startup.bat bang tay).
:: Windows Service KHONG doc setenv.bat - bien moi truong cua service duoc dat o buoc cai service.
:: setenv.bat do script nay sinh ra: muon doi cau hinh thi sua phan [CAU HINH] o tren, khong sua tay.
:: Ban cu duoc luu lai thanh setenv.bat.bak truoc khi ghi de.
echo  -- Ghi bien moi truong vao setenv.bat...
if exist "%TOMCAT_HOME%\bin\setenv.bat" copy /y "%TOMCAT_HOME%\bin\setenv.bat" "%TOMCAT_HOME%\bin\setenv.bat.bak" >nul
(
    echo @echo off
    echo chcp 65001 ^>nul
    echo rem === File nay duoc sinh tu dong boi deploy-jeus.bat - KHONG sua tay ===
    echo set "JAVA_HOME=%JAVA_HOME_JDK21%"
    echo set "DB_URL=%DB_URL%"
    echo set "DB_USERNAME=%DB_USERNAME%"
    echo set "DB_PASSWORD=%DB_PASSWORD%"
    echo set "PHOTO_UPLOAD_PATH=%PHOTO_UPLOAD_PATH%"
    echo set "SESSION_COOKIE_SECURE=%SESSION_COOKIE_SECURE%"
    echo set "SPRING_PROFILES_ACTIVE=%SPRING_PROFILE%"
    echo set "SQL_LOG_LEVEL=%SQL_LOG_LEVEL%"
    echo set "CONSOLE_LOG_LEVEL=%CONSOLE_LOG_LEVEL%"
    echo set "JAVA_OPTS=-Xms%TOMCAT_JVM_MS%m -Xmx%TOMCAT_JVM_MX%m -Dfile.encoding=UTF-8 -Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8 %EXTRA_JAVA_OPTS% -XX:+HeapDumpOnOutOfMemoryError -XX:HeapDumpPath=%TOMCAT_HOME%\logs"
) > "%TOMCAT_HOME%\bin\setenv.bat"
echo  [OK] Ghi xong: %TOMCAT_HOME%\bin\setenv.bat ^(ban cu: setenv.bat.bak^)
echo.

if /i "%TOMCAT_RUN_MODE%"=="service" goto :TC_SERVICE_PREPARE


:: ---------- Che do console: dung Tomcat dang chay ----------
echo  -- Dang dung Tomcat (neu dang chay)...
call "%TOMCAT_HOME%\bin\shutdown.bat" >nul 2>&1
timeout /t 4 /nobreak >nul
echo  [OK] Da gui lenh shutdown.
echo.
goto :TC_CHECK_PORT


:: ---------- Che do service: tim procrun + JVM, dung service cu ----------
:TC_SERVICE_PREPARE
:: Tim tomcatXX.exe (procrun) - bo qua tomcatXXw.exe (GUI cau hinh)
set "TC_EXE="
for %%f in ("%TOMCAT_HOME%\bin\tomcat*.exe") do (
    set "TC_EXE_NAME=%%~nf"
    if /i not "!TC_EXE_NAME:~-1!"=="w" set "TC_EXE=%%~ff"
)
if not defined TC_EXE (
    echo  [LOI] Khong tim thay tomcatXX.exe trong %TOMCAT_HOME%\bin
    echo        Can ban Tomcat "Windows zip" ^(32-bit/64-bit Windows zip^), khong phai ban "zip" thuong.
    pause
    exit /b 1
)
set "TC_JVM=%JAVA_HOME_JDK21%\bin\server\jvm.dll"
if not exist "%TC_JVM%" (
    echo  [LOI] Khong tim thay JVM: %TC_JVM%
    pause
    exit /b 1
)
echo  -- Procrun: %TC_EXE%

set TC_SVC_EXISTS=0
sc query "%TOMCAT_SERVICE_NAME%" >nul 2>&1
if not errorlevel 1 set TC_SVC_EXISTS=1

if "%TC_SVC_EXISTS%"=="0" goto :TC_CHECK_PORT

echo  -- Dang dung service %TOMCAT_SERVICE_NAME% (neu dang chay)...
net stop "%TOMCAT_SERVICE_NAME%" >nul 2>&1
set TC_WAIT=0
:TC_WAIT_STOP
sc query "%TOMCAT_SERVICE_NAME%" | find "STOPPED" >nul
if not errorlevel 1 goto :TC_STOPPED
set /a TC_WAIT+=2
if !TC_WAIT! GEQ 120 (
    echo  [LOI] Service %TOMCAT_SERVICE_NAME% khong dung sau 120 giay.
    echo        Kiem tra trong services.msc / Task Manager ^(process %TC_EXE%^).
    pause
    exit /b 1
)
timeout /t 2 /nobreak >nul
goto :TC_WAIT_STOP
:TC_STOPPED
echo  [OK] Service da dung.
echo.


:: ---------- Kiem tra port da duoc giai phong ----------
:TC_CHECK_PORT
set TC_WAIT=0
:TC_WAIT_PORT
netstat -ano -p tcp | findstr /c:":%TOMCAT_HTTP_PORT% " | findstr "LISTENING" >nul
if errorlevel 1 goto :TC_PORT_FREE
set /a TC_WAIT+=2
if !TC_WAIT! GEQ 30 (
    echo  [LOI] Port %TOMCAT_HTTP_PORT% van dang bi chiem.
    echo        Co the Tomcat dang chay o che do khac ^(console/service^) hoac ung dung khac dung port nay.
    echo        Xem process: netstat -ano ^| findstr :%TOMCAT_HTTP_PORT%
    pause
    exit /b 1
)
timeout /t 2 /nobreak >nul
goto :TC_WAIT_PORT
:TC_PORT_FREE


:: ---------- Backup ban deploy cu (de rollback) ----------
set "BACKUP_DIR=%TOMCAT_HOME%\backup"
set "LAST_BACKUP="
for /f %%t in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set TS=%%t
if exist "%TOMCAT_HOME%\webapps\%TOMCAT_APP_NAME%\" (
    if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%"
    echo  -- Backup ban cu -^> backup\%TOMCAT_APP_NAME%_!TS!
    move "%TOMCAT_HOME%\webapps\%TOMCAT_APP_NAME%" "%BACKUP_DIR%\%TOMCAT_APP_NAME%_!TS!" >nul
    if errorlevel 1 (
        echo  [LOI] Khong di chuyen duoc webapps\%TOMCAT_APP_NAME% - file dang bi khoa.
        echo        Dong Explorer/editor dang mo thu muc nay roi chay lai.
        pause
        exit /b 1
    )
    set "LAST_BACKUP=%BACKUP_DIR%\%TOMCAT_APP_NAME%_!TS!"
)
:: Chi giu lai %TOMCAT_BACKUP_KEEP% ban backup moi nhat
if exist "%BACKUP_DIR%" (
    powershell -NoProfile -Command "Get-ChildItem -LiteralPath '%BACKUP_DIR%' -Directory -Filter '%TOMCAT_APP_NAME%_*' | Sort-Object Name -Descending | Select-Object -Skip %TOMCAT_BACKUP_KEEP% | Remove-Item -Recurse -Force"
)
if exist "%TOMCAT_HOME%\webapps\%TOMCAT_APP_NAME%.war" (
    del /f /q "%TOMCAT_HOME%\webapps\%TOMCAT_APP_NAME%.war"
    echo        Xoa OK: webapps\%TOMCAT_APP_NAME%.war
)
:: Xoa cache JSP/class da compile cua ban cu
if exist "%TOMCAT_HOME%\work\Catalina\localhost\%TOMCAT_APP_NAME%\" (
    rmdir /s /q "%TOMCAT_HOME%\work\Catalina\localhost\%TOMCAT_APP_NAME%"
)
echo  [OK] Da don ban cu.
echo.


:: ---------- Copy exploded-war vao webapps ----------
echo  -- Dang copy exploded-war vao webapps\%TOMCAT_APP_NAME%\...
robocopy "%EXPLODED_WAR%" "%TOMCAT_HOME%\webapps\%TOMCAT_APP_NAME%" /E /IS /IT /NFL /NDL /NJH /NJS
if %ERRORLEVEL% GEQ 8 (
    echo.
    echo  [LOI] Robocopy that bai! ERRORLEVEL=%ERRORLEVEL%
    pause
    exit /b 1
)
echo  [OK] Copy thanh cong: %TOMCAT_HOME%\webapps\%TOMCAT_APP_NAME%\
echo.

if /i "%TOMCAT_RUN_MODE%"=="service" goto :TC_SERVICE_INSTALL


:: ---------- Che do console: khoi dong ----------
:: Khoi dong Tomcat trong cua so console UTF-8 (chcp 65001) de log tieng Viet khong bi loi font
:: (startup.bat mo cua so moi voi code page mac dinh 437 -> log UTF-8 hien thi sai)
echo  -- Khoi dong Tomcat (console)...
start "HR-11 Tomcat" cmd /k "chcp 65001 >nul & "%TOMCAT_HOME%\bin\catalina.bat" run"
echo.
echo  ================================================
echo    DEPLOY TOMCAT (CONSOLE) THANH CONG!
echo  ================================================
echo.
echo    URL truy cap : %APP_URL%
echo    Doi den khi thay dong: "Started Hr11Application in X.XXX seconds"
echo  ================================================
echo.
pause
exit /b 0


:: ---------- Che do service: cai dat / cap nhat Windows Service ----------
:TC_SERVICE_INSTALL
:: Tham so JVM (dau ; phan cach). Cac -D catalina.* giong service.bat goc cua Tomcat.
set "TC_CLASSPATH=%TOMCAT_HOME%\bin\bootstrap.jar;%TOMCAT_HOME%\bin\tomcat-juli.jar"
set "TC_JVM_OPTS=-Dcatalina.home=%TOMCAT_HOME%;-Dcatalina.base=%TOMCAT_HOME%;-Djava.io.tmpdir=%TOMCAT_HOME%\temp;-Djava.util.logging.manager=org.apache.juli.ClassLoaderLogManager;-Djava.util.logging.config.file=%TOMCAT_HOME%\conf\logging.properties;-Dfile.encoding=UTF-8;-Dstdout.encoding=UTF-8;-Dstderr.encoding=UTF-8;-XX:+HeapDumpOnOutOfMemoryError;-XX:HeapDumpPath=%TOMCAT_HOME%\logs;-XX:+ExitOnOutOfMemoryError"
:: Them EXTRA_JAVA_OPTS (doi dau cach -> dau ; theo cu phap procrun)
if not "%EXTRA_JAVA_OPTS%"=="" set "TC_JVM_OPTS=%TC_JVM_OPTS%;%EXTRA_JAVA_OPTS: =;%"
:: Bat buoc voi Java 9+ (giong service.bat cua Tomcat 10.1)
set "TC_JVM_OPTS9=--add-opens=java.base/java.lang=ALL-UNNAMED;--add-opens=java.base/java.io=ALL-UNNAMED;--add-opens=java.base/java.util=ALL-UNNAMED;--add-opens=java.base/java.util.concurrent=ALL-UNNAMED;--add-opens=java.rmi/sun.rmi.transport=ALL-UNNAMED"
:: Bien moi truong cho ung dung (thay cho setenv.bat)
set "TC_ENV=DB_URL=%DB_URL%;DB_USERNAME=%DB_USERNAME%;DB_PASSWORD=%DB_PASSWORD%;PHOTO_UPLOAD_PATH=%PHOTO_UPLOAD_PATH%;SESSION_COOKIE_SECURE=%SESSION_COOKIE_SECURE%;SPRING_PROFILES_ACTIVE=%SPRING_PROFILE%;SQL_LOG_LEVEL=%SQL_LOG_LEVEL%;CONSOLE_LOG_LEVEL=%CONSOLE_LOG_LEVEL%"

:: //IS// = cai moi, //US// = cap nhat (tham so "--" ghi de gia tri cu, khong bi nhan doi)
if "%TC_SVC_EXISTS%"=="1" (
    set "TC_VERB=//US//"
    echo  -- Cap nhat cau hinh service %TOMCAT_SERVICE_NAME%...
) else (
    set "TC_VERB=//IS//"
    echo  -- Cai dat service %TOMCAT_SERVICE_NAME%...
)
"%TC_EXE%" %TC_VERB%%TOMCAT_SERVICE_NAME% ^
    --DisplayName "%TOMCAT_SERVICE_DISPLAY%" ^
    --Description "HR-11 (Spring Boot 3 / Tomcat 10) - Hanwha Vision Vietnam HR" ^
    --Install "%TC_EXE%" ^
    --Startup auto ^
    --Jvm "%TC_JVM%" ^
    --Classpath "%TC_CLASSPATH%" ^
    --StartMode jvm ^
    --StopMode jvm ^
    --StartPath "%TOMCAT_HOME%" ^
    --StopPath "%TOMCAT_HOME%" ^
    --StartClass org.apache.catalina.startup.Bootstrap ^
    --StopClass org.apache.catalina.startup.Bootstrap ^
    --StartParams start ^
    --StopParams stop ^
    --StopTimeout 60 ^
    --LogPath "%TOMCAT_HOME%\logs" ^
    --LogPrefix commons-daemon ^
    --StdOutput auto ^
    --StdError auto ^
    --JvmOptions "%TC_JVM_OPTS%" ^
    --JvmOptions9 "%TC_JVM_OPTS9%" ^
    --JvmMs %TOMCAT_JVM_MS% ^
    --JvmMx %TOMCAT_JVM_MX% ^
    --Environment "%TC_ENV%"
if errorlevel 1 (
    echo  [LOI] Cai dat/cap nhat service that bai. Xem %TOMCAT_HOME%\logs\commons-daemon.*.log
    pause
    exit /b 1
)
:: Tu restart service khi bi dung bat thuong (crash, OutOfMemory -> ExitOnOutOfMemoryError)
sc failure "%TOMCAT_SERVICE_NAME%" reset= 86400 actions= restart/60000/restart/60000/restart/60000 >nul
sc failureflag "%TOMCAT_SERVICE_NAME%" 1 >nul
echo  [OK] Service da cai dat: tu khoi dong cung Windows, tu restart khi loi.
echo.

:: Script don log cu + Scheduled Task chay hang ngay luc 02:00
(
    echo @echo off
    echo forfiles /p "%TOMCAT_HOME%\logs" /m *.log /d -%LOG_KEEP_DAYS% /c "cmd /c del /q @path" ^>nul 2^>^&1
    echo forfiles /p "%TOMCAT_HOME%\logs" /m *.txt /d -%LOG_KEEP_DAYS% /c "cmd /c del /q @path" ^>nul 2^>^&1
) > "%TOMCAT_HOME%\bin\hr11-log-cleanup.bat"
schtasks /create /tn "%TOMCAT_SERVICE_NAME%-LogCleanup" /sc daily /st 02:00 /ru SYSTEM /tr "\"%TOMCAT_HOME%\bin\hr11-log-cleanup.bat\"" /f >nul 2>&1
if errorlevel 1 (
    echo  [CANH BAO] Khong tao duoc Scheduled Task don log - log cu se khong tu xoa.
) else (
    echo  [OK] Don log tu dong: xoa log ^> %LOG_KEEP_DAYS% ngay, hang ngay 02:00 ^(Task: %TOMCAT_SERVICE_NAME%-LogCleanup^)
)
echo.

:: Khoi dong service
echo  -- Khoi dong service %TOMCAT_SERVICE_NAME%...
net start "%TOMCAT_SERVICE_NAME%" >nul
if errorlevel 1 (
    echo  [LOI] Khong khoi dong duoc service. Xem log trong %TOMCAT_HOME%\logs
    goto :TC_DEPLOY_FAILED
)

:: Health check: doi /actuator/health tra ve 200 (UP = ung dung + ket noi DB OK)
echo  -- Health check %HEALTH_URL% (toi da %HEALTH_TIMEOUT_SEC% giay)...
powershell -NoProfile -Command "$end=(Get-Date).AddSeconds(%HEALTH_TIMEOUT_SEC%); while((Get-Date) -lt $end){ try { $r=Invoke-WebRequest -UseBasicParsing -Uri '%HEALTH_URL%' -TimeoutSec 10; if($r.StatusCode -eq 200){ exit 0 } } catch {}; Start-Sleep -Seconds 5 }; exit 1"
if errorlevel 1 (
    echo  [LOI] Ung dung khong san sang sau %HEALTH_TIMEOUT_SEC% giay ^(hoac DB DOWN^).
    goto :TC_DEPLOY_FAILED
)

echo.
echo  ================================================
echo    DEPLOY TOMCAT (SERVICE) THANH CONG!
echo  ================================================
echo.
echo    URL truy cap : %APP_URL%
echo    Service      : %TOMCAT_SERVICE_NAME%  ^(services.msc^)
echo    Heap JVM     : %TOMCAT_JVM_MS%m - %TOMCAT_JVM_MX%m, profile: %SPRING_PROFILE%
echo    Log ung dung : %TOMCAT_HOME%\logs\hr-application.log
echo    Backup cu    : %LAST_BACKUP%
echo.
echo    Theo doi log (PowerShell):
echo      Get-Content "%TOMCAT_HOME%\logs\hr-application.log" -Wait -Tail 50
echo  ================================================
echo.
pause
exit /b 0


:TC_DEPLOY_FAILED
echo.
echo  ---- 40 dong cuoi log ung dung ----
if exist "%TOMCAT_HOME%\logs\hr-application.log" (
    powershell -NoProfile -Command "Get-Content -LiteralPath '%TOMCAT_HOME%\logs\hr-application.log' -Tail 40"
) else (
    echo  ^(chua co hr-application.log - xem cac file *-stderr.*.log trong %TOMCAT_HOME%\logs^)
)
echo.
echo  ================================================
echo    DEPLOY THAT BAI
echo  ================================================
if defined LAST_BACKUP (
    echo    Rollback ve ban truoc ^(chay cmd quyen Administrator^):
    echo      net stop %TOMCAT_SERVICE_NAME%
    echo      rmdir /s /q "%TOMCAT_HOME%\webapps\%TOMCAT_APP_NAME%"
    echo      move "%LAST_BACKUP%" "%TOMCAT_HOME%\webapps\%TOMCAT_APP_NAME%"
    echo      net start %TOMCAT_SERVICE_NAME%
)
echo  ================================================
echo.
pause
exit /b 1


:: ====================================================
::   DEPLOY: JEUS 8.5
::   LUU Y: JEUS 8.5 chi ho tro Java EE 7 (javax.servlet) + JDK 8,
::   KHONG chay duoc Spring Boot 3 (Jakarta EE 10, Java 21). Giu lai de tham khao.
:: ====================================================
:DEPLOY_JEUS
echo  [4/4] Deploy len JEUS 8.5...
echo.
echo  [CANH BAO] JEUS 8.5 ^(javax, JDK 8^) KHONG chay duoc ung dung Spring Boot 3 / Java 21 nay.
echo             Khuyen nghi dung: deploy-jeus.bat tomcat
echo.

:: Kiem tra thu muc JEUS
if not exist "%JEUS_HOME%" (
    echo  [LOI] Khong tim thay JEUS tai: %JEUS_HOME%
    echo        Sua bien JEUS_HOME trong phan [CAU HINH] cua file nay.
    pause
    exit /b 1
)

:: Kiem tra exploded-war
if not exist "%EXPLODED_WAR%\WEB-INF" (
    echo  [LOI] Khong tim thay exploded-war: %EXPLODED_WAR%
    echo        WEB-INF khong ton tai trong thu muc exploded-war.
    pause
    exit /b 1
)

set JEUS_DEPLOY_TARGET=%JEUS_HOME%\resource\%JEUS_APP_NAME%

:: Tao thu muc deploy neu chua co
if not exist "%JEUS_DEPLOY_TARGET%" (
    mkdir "%JEUS_DEPLOY_TARGET%"
    echo  [OK] Tao moi: %JEUS_DEPLOY_TARGET%
)

:: Copy exploded-war vao JEUS deploy dir
echo  -- Dang copy exploded-war vao JEUS deploy dir...
robocopy "%EXPLODED_WAR%" "%JEUS_DEPLOY_TARGET%" /E /IS /IT /NFL /NDL /NJH /NJS
if %ERRORLEVEL% GEQ 8 (
    echo.
    echo  [LOI] Robocopy that bai! ERRORLEVEL=%ERRORLEVEL%
    pause
    exit /b 1
)
echo  [OK] Copy thanh cong: %JEUS_DEPLOY_TARGET%
echo.

echo  ================================================
echo    DEPLOY JEUS 8.5 - BUOC TIEP THEO (MANUAL)
echo  ================================================
echo.
echo  [A] Them bien moi truong vao JEUS JVM Config:
echo.
echo      Mo WebAdmin: http://%JEUS_SERVER_HOST%:%JEUS_ADMIN_PORT%/webadmin
echo      -^> Server -^> %JEUS_SERVER_NAME% -^> JVM Config -^> JVM Option
echo.
echo      Them cac dong sau:
echo        -DDB_URL=%DB_URL%
echo        -DDB_USERNAME=%DB_USERNAME%
echo        -DDB_PASSWORD=%DB_PASSWORD%
echo        -DPHOTO_UPLOAD_PATH=%PHOTO_UPLOAD_PATH%
echo        -DSESSION_COOKIE_SECURE=%SESSION_COOKIE_SECURE%
echo        -Dfile.encoding=UTF-8
echo.
echo  [B] Dang ky ung dung (lan dau trien khai):
echo.
echo      Tren WebAdmin:
echo        App Name    : %JEUS_APP_NAME%
echo        Deploy Path : %JEUS_DEPLOY_TARGET%
echo        Context Root: %JEUS_CONTEXT_PATH%
echo        Target      : %JEUS_SERVER_NAME%
echo.
echo      Hoac qua jeusadmin CLI:
echo        deploy -id %JEUS_APP_NAME% -path "%JEUS_DEPLOY_TARGET%" -contextpath %JEUS_CONTEXT_PATH% -target %JEUS_SERVER_NAME%
echo.
echo  [C] Da dang ky roi (lan redeploy):
echo.
echo        redeploy -id %JEUS_APP_NAME%
echo.
echo  [D] URL truy cap:
echo        http://%JEUS_SERVER_HOST%:PORT%JEUS_CONTEXT_PATH%
echo        (Kiem tra port HTTP trong JEUS WebAdmin)
echo  ================================================
echo.
pause
exit /b 0


:: ====================================================
:BUILD_ONLY_DONE
echo  ================================================
echo    BUILD THANH CONG - Khong deploy
echo  ================================================
echo.
echo    Exploded WAR (copy sang server de deploy):
echo      %EXPLODED_WAR%
echo.
echo    WAR file (chay doc lap duoc: java -jar HR-11.war):
echo      %WAR_FILE%
echo.
echo    De deploy:
echo      deploy-jeus.bat tomcat   -^> Deploy len Tomcat 10.x (che do: %TOMCAT_RUN_MODE%)
echo  ================================================
echo.
pause
exit /b 0
