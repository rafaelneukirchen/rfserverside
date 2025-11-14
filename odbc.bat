@echo off
set bil=BILLING
set acc=RF_User
set wld=RF_World

%WINDIR%\System32\odbcconf.exe CONFIGDSN "SQL Server" "DSN=%bil%|SERVER=127.0.0.1|Database=%bil%|UID=sa|PWD=sqlserver@neuk123"
%WINDIR%\System32\odbcconf.exe CONFIGDSN "SQL Server" "DSN=%acc%|SERVER=127.0.0.1|Database=%acc%|UID=sa|PWD=sqlserver@neuk123"
%WINDIR%\System32\odbcconf.exe CONFIGDSN "SQL Server" "DSN=%wld%|SERVER=127.0.0.1|Database=%wld%|UID=sa|PWD=sqlserver@neuk123"