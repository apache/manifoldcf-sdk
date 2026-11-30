@ECHO OFF
REM Licensed to the Apache Software Foundation (ASF) under one or more
REM contributor license agreements.  See the NOTICE file distributed with
REM this work for additional information regarding copyright ownership.
REM The ASF licenses this file to You under the Apache License, Version 2.0
REM (the "License"); you may not use this file except in compliance with
REM the License.  You may obtain a copy of the License at
REM
REM     http://www.apache.org/licenses/LICENSE-2.0
REM
REM Unless required by applicable law or agreed to in writing, software
REM distributed under the License is distributed on an "AS IS" BASIS,
REM WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
REM See the License for the specific language governing permissions and
REM limitations under the License.

SETLOCAL

IF EXIST mvnw.cmd (
    SET MVN_EXEC=mvnw.cmd
) ELSE IF NOT "%M2_HOME%"=="" (
    SET MVN_EXEC=%M2_HOME%\bin\mvn
) ELSE (
    SET MVN_EXEC=mvn
)

IF "%~1"=="" GOTO USAGE
IF "%~1"=="build" GOTO DO_BUILD
IF "%~1"=="build_local" GOTO DO_BUILD_LOCAL
IF "%~1"=="build_test" GOTO DO_BUILD_TEST
IF "%~1"=="build_start" GOTO DO_BUILD_START
IF "%~1"=="build_start_springboot" GOTO DO_BUILD_START_SPRINGBOOT
IF "%~1"=="build_start_local" GOTO DO_BUILD_START_LOCAL
IF "%~1"=="start" GOTO DO_START
IF "%~1"=="start_springboot" GOTO DO_START_SPRINGBOOT
IF "%~1"=="start_local" GOTO DO_START_LOCAL
IF "%~1"=="stop" GOTO DO_STOP
IF "%~1"=="stop_springboot" GOTO DO_STOP_SPRINGBOOT
IF "%~1"=="stop_local" GOTO DO_STOP_LOCAL
IF "%~1"=="unittests" GOTO DO_UNITTESTS
IF "%~1"=="integrationtests" GOTO DO_INTEGRATIONTESTS
IF "%~1"=="clean" GOTO DO_CLEAN
IF "%~1"=="purge" GOTO DO_PURGE
GOTO USAGE

:DO_BUILD
call %MVN_EXEC% clean install -DskipTests -DskipITs
GOTO END

:DO_BUILD_LOCAL
call %MVN_EXEC% clean install -DskipTests -DskipITs -Plocal
GOTO END

:DO_BUILD_TEST
call %MVN_EXEC% clean verify
GOTO END

:DO_BUILD_START
call %MVN_EXEC% clean install docker:build docker:start -DskipTests -DskipITs
GOTO END

:DO_BUILD_START_SPRINGBOOT
call %MVN_EXEC% clean install docker:build docker:start -DskipTests -DskipITs -Pspring-boot
GOTO END

:DO_BUILD_START_LOCAL
call %MVN_EXEC% clean install docker:build docker:start -DskipTests -DskipITs -Plocal
GOTO END

:DO_START
call %MVN_EXEC% docker:start
GOTO END

:DO_START_SPRINGBOOT
call %MVN_EXEC% docker:start -Pspring-boot
GOTO END

:DO_START_LOCAL
call %MVN_EXEC% docker:start -Plocal
GOTO END

:DO_STOP
call %MVN_EXEC% docker:stop
GOTO END

:DO_STOP_SPRINGBOOT
call %MVN_EXEC% docker:stop -Pspring-boot
GOTO END

:DO_STOP_LOCAL
call %MVN_EXEC% docker:stop -Plocal
GOTO END

:DO_UNITTESTS
call %MVN_EXEC% clean test
GOTO END

:DO_INTEGRATIONTESTS
call %MVN_EXEC% clean verify
GOTO END

:DO_CLEAN
call %MVN_EXEC% clean
GOTO END

:DO_PURGE
docker volume rm mcf-maven-repo
docker volume rm mcf-app-volume
docker image rm mcf-sdk-init
GOTO END

:USAGE
echo Usage: %0 {build^|build_local^|build_test^|build_start^|build_start_springboot^|build_start_local^|start^|start_springboot^|start_local^|stop^|stop_springboot^|stop_local^|unittests^|integrationtests^|clean^|purge}
EXIT /B 1

:END
EXIT /B %ERRORLEVEL%
