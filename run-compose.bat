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

SET COMPOSE_FILE_PATH=%CD%\target\docker-compose\docker-compose.yml
SET MVN_PROFILE_ARG=

IF "%~1"=="--spring-boot" (
    SET MVN_PROFILE_ARG=-Pspring-boot
    SHIFT
) ELSE IF "%MCF_PROFILE%"=="spring-boot" (
    SET MVN_PROFILE_ARG=-Pspring-boot
) ELSE IF "%MCF_PROFILE%"=="local" (
    SET MVN_PROFILE_ARG=-Plocal
)

IF EXIST mvnw.cmd (
    SET MVN_EXEC=mvnw.cmd
) ELSE IF NOT "%M2_HOME%"=="" (
    SET MVN_EXEC=%M2_HOME%\bin\mvn
) ELSE (
    SET MVN_EXEC=mvn
)

IF "%~1"=="" GOTO USAGE
IF "%~1"=="build_start" GOTO DO_BUILD_START
IF "%~1"=="start" GOTO DO_START
IF "%~1"=="reload_mcf" GOTO DO_RELOAD_MCF
IF "%~1"=="stop" GOTO DO_STOP
IF "%~1"=="unittests" GOTO DO_UNITTESTS
IF "%~1"=="integrationtests" GOTO DO_INTEGRATIONTESTS
IF "%~1"=="tail" GOTO DO_TAIL
IF "%~1"=="purge" GOTO DO_PURGE
GOTO USAGE

:DO_BUILD_START
IF EXIST "%COMPOSE_FILE_PATH%" docker compose -f "%COMPOSE_FILE_PATH%" down
call %MVN_EXEC% clean install -DskipTests -DskipITs %MVN_PROFILE_ARG%
IF ERRORLEVEL 1 GOTO END
docker volume create mcf-postgres-volume >NUL
docker compose -f "%COMPOSE_FILE_PATH%" up --build -d --remove-orphans
IF ERRORLEVEL 1 GOTO END
docker compose -f "%COMPOSE_FILE_PATH%" logs -f
GOTO END

:DO_START
docker volume create mcf-postgres-volume >NUL
docker compose -f "%COMPOSE_FILE_PATH%" up --build -d --remove-orphans
IF ERRORLEVEL 1 GOTO END
docker compose -f "%COMPOSE_FILE_PATH%" logs -f
GOTO END

:DO_RELOAD_MCF
IF EXIST "%COMPOSE_FILE_PATH%" (
    docker compose -f "%COMPOSE_FILE_PATH%" kill mcf-current-project
    docker compose -f "%COMPOSE_FILE_PATH%" rm -f mcf-current-project
)
call %MVN_EXEC% clean install -pl mcf-extensions-jar,mcf-docker-overlay %MVN_PROFILE_ARG%
IF ERRORLEVEL 1 GOTO END
docker volume create mcf-postgres-volume >NUL
docker compose -f "%COMPOSE_FILE_PATH%" up --build -d --remove-orphans
IF ERRORLEVEL 1 GOTO END
docker compose -f "%COMPOSE_FILE_PATH%" logs -f
GOTO END

:DO_STOP
IF EXIST "%COMPOSE_FILE_PATH%" docker compose -f "%COMPOSE_FILE_PATH%" down
GOTO END

:DO_UNITTESTS
call %MVN_EXEC% clean test %MVN_PROFILE_ARG%
GOTO END

:DO_INTEGRATIONTESTS
call %MVN_EXEC% clean verify %MVN_PROFILE_ARG%
GOTO END

:DO_TAIL
docker compose -f "%COMPOSE_FILE_PATH%" logs -f
GOTO END

:DO_PURGE
IF EXIST "%COMPOSE_FILE_PATH%" docker compose -f "%COMPOSE_FILE_PATH%" down
docker volume rm mcf-postgres-volume
GOTO END

:USAGE
echo Usage: %0 [--spring-boot] {build_start^|start^|reload_mcf^|stop^|unittests^|integrationtests^|tail^|purge}
EXIT /B 1

:END
EXIT /B %ERRORLEVEL%
