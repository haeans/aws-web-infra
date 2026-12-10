# 00-basics

## 목표

WSL2 우분투에서 리눅스 기본 명령, 파일 권한, 패키지 설치를 익힌다.
아파치 웹 서버를 직접 설치하고 실행한다.
수동 설치 과정을 셸 스크립트 한 개로 재현한다.

## 구성도

![00-basics 구성도](images/diagram-basics.png)

WSL2 우분투 안에서 p2~p6의 결과물이 어떻게 연결되는지 나타냈다.
`install-apache.sh`가 apache2를 설치하고 켜면, root 부모 프로세스가 `/etc/apache2` 설정을 읽어 80과 8080 포트를 열고, www-data 자식 프로세스가 요청을 받아 사이트 파일을 응답하고 로그를 남긴다.
원본은 `images/diagram-basics.drawio`이며 draw.io로 열어 고칠 수 있다.

## 수행 과정

참고 교재는 Do it 리눅스 입문이다.

| 파트 | 교재 범위 | 결과물 | 상태 |
|---|---|---|---|
| p1 기본 명령과 경로 | 02-4, 03장, 04-1, 04-2 | 실습 폴더 구조 | 완료 |
| p2 사용자와 권한 | 04-3, 04-4 | 권한을 바꾼 파일 | 완료 |
| p3 패키지와 프로세스 | 05-1의 apt, 05-3 | 설치한 패키지 목록 | 완료 |
| p4 문서 편집과 로그 | 06-1, 06-2, 06-3 | 편집한 설정 파일 | 완료 |
| p5 웹 서버 | 08-1, 08-2, 08-3의 아파치 부분 | 8080 포트 사이트 `files/p5.conf` | 완료 |
| p6 셸 스크립트 | 07-1, 07-2, 07-3 | `files/install-apache.sh` | 완료 |

### p1 기본 명령과 경로

실습 환경은 WSL2 우분투 24.04이다.
실습 폴더는 `~/practice`이다.

| 순서 | 명령 | 한 일 |
|---|---|---|
| 1 | `pwd`, `cd /`, `cd ~`, `cd ..` | 현재 위치를 확인하고 루트, 홈, 상위 폴더로 이동했다. |
| 2 | `ls -a`, `ls -l`, `ls -R` | 숨김 파일, 상세 정보, 하위 폴더 목록을 확인했다. |
| 3 | `mkdir -p web/html web/logs` | 중간 폴더까지 한 번에 만들었다. |
| 4 | `touch memo.txt` | 빈 파일을 만들었다. |
| 5 | `cp memo.txt web/html/index.html` | 파일을 다른 이름으로 복사했다. |
| 6 | `mv memo.txt web/logs/access.log` | 파일을 옮기면서 이름을 바꿨다. |
| 7 | `rm -i trash.txt` | 확인을 거쳐 파일을 지웠다. |
| 8 | `getconf LONG_BIT` | 운영체제가 64비트인 것을 확인했다. |
| 9 | `sudo apt install tree` | 검증에 쓸 tree를 설치했다. |

운영체제 확인 캡처는 `images/p1-os-version.png`이다.

최종 구조는 다음과 같다.

```
.
└── web
    ├── html
    │   └── index.html
    └── logs
        └── access.log

4 directories, 2 files
```

### p2 사용자와 권한

실습 파일은 `~/practice/perm-lab/note.txt`이다.
`ls -l` 출력은 권한, 하드 링크 수, 소유자, 그룹, 크기, 수정 시간, 이름 순서이다.

| 순서 | 명령 | 한 일 |
|---|---|---|
| 1 | `touch note.txt`, `ls -l note.txt` | 파일을 만들고 기본 권한 `-rw-r--r--`을 읽었다. |
| 2 | `chmod 754 note.txt` | 소유자 rwx, 그룹 r-x, 그 외 r--로 바꿨다. |
| 3 | `chmod 600 note.txt` | 소유자만 읽고 쓰게 바꿨다. |
| 4 | `chmod 644 note.txt` | 기본 권한으로 되돌렸다. |
| 5 | `whoami`, `id` | 현재 사용자와 uid, gid, 속한 그룹을 확인했다. |
| 6 | `sudo whoami`, `sudo id` | 관리자 권한으로 실행하면 root로 나오는 것을 확인했다. |
| 7 | `sudo chown root:root note.txt` | 소유자와 그룹을 root로 바꿨다. |
| 8 | `echo hello > note.txt` | 그 외 사용자 권한이 r--라서 `Permission denied`가 나왔다. |
| 9 | `sudo chown haeans:haeans note.txt`, `echo hello > note.txt`, `cat note.txt` | 소유자를 되돌리자 쓰기가 되고 hello가 출력됐다. |

소유자 변경 전후 확인 캡처는 `images/p2-permission.png`이다.

### p3 패키지와 프로세스

이 섹션은 W46-T4 범위인 apt와 W46-T5 범위인 명령어 찾기, 프로세스를 쓴다.

#### apt

| 순서 | 명령 | 한 일 |
|---|---|---|
| 1 | `sudo apt update` | 패키지 목록을 새로 받았다. 125개가 업그레이드 가능하다고 나왔다. |
| 2 | `apt list --upgradable \| head -n 6` | 새 버전이 있는 패키지와 설치된 버전을 확인했다. |
| 3 | `cowsay hi` | 설치 전에 `Command 'cowsay' not found`가 나오는 기준 상태를 확인했다. |
| 4 | `sudo apt install cowsay` | cowsay를 설치했다. |
| 5 | `cowsay hi` | 말풍선과 소 그림이 출력되는 것을 확인했다. |
| 6 | `sudo apt remove cowsay`, `cowsay hi` | 삭제한 뒤 `Command 'cowsay' not found`가 다시 나오는 것을 확인했다. |

`update`는 새 버전 목록만 받고 `upgrade`는 설치된 프로그램을 실제로 바꾼다.
이번에는 시스템 전체가 바뀌는 `upgrade`를 실행하지 않았다.

#### 명령어 찾기

| 순서 | 명령 | 한 일 |
|---|---|---|
| 1 | `man ls` | 매뉴얼을 열고 `/-S`로 `-S` 옵션 설명을 찾았다. `q`로 닫았다. |
| 2 | `ls -lS /etc \| head -n 6` | `-S`로 큰 파일부터 정렬해 앞 6줄을 확인했다. |
| 3 | `which ls`, `whereis ls` | 실행 파일 경로 하나와 실행 파일과 매뉴얼 파일 경로를 비교했다. |
| 4 | `find ~/practice -name "*.txt"` | 이름 조건으로 `note.txt`를 찾았다. |
| 5 | `find ~/practice -type d`, `find ~/practice -type f` | 종류 조건으로 폴더와 파일을 나눠 찾았다. |
| 6 | `find /etc -type f -size +10k \| head -n 8` | 크기 조건으로 10240바이트보다 큰 파일을 찾았다. |

옵션은 대소문자를 구분한다. `-s`는 크기를 출력하고 `-S`는 큰 파일부터 정렬한다.
`which`는 실행되는 파일 하나를 보여 주고 `whereis`는 실행 파일과 매뉴얼 파일을 함께 보여 준다.
`-size`의 `k`는 1024바이트이고 `+10k`는 10240바이트보다 큰 파일이다.
`ls -l`의 파일 종류는 `-`이고 `find -type`의 일반 파일은 `f`이다.
권한이 없는 폴더는 `find`가 `Permission denied`를 출력하고 건너뛴다.

#### 프로세스

| 순서 | 명령 | 한 일 |
|---|---|---|
| 1 | `sleep 300 &` | 오래 실행되는 프로세스를 백그라운드로 띄웠다. |
| 2 | `ps -f` | sleep의 PID와 PPID를 확인했다. PPID가 현재 셸 `bash`의 PID와 같았다. |
| 3 | `pstree -p` | 같은 PID를 트리로 다시 찾고 `systemd(1)`부터 `bash`, `sleep`까지 이어지는 부모 관계를 확인했다. |
| 4 | `kill PID`, `ps -f` | TERM 신호를 보내고 다시 찾았을 때 sleep이 없는 것을 확인했다. |
| 5 | `kill $! ; wait $! ; echo "$?"` | 종료 상태를 회수해 143을 확인했다. |

`kill` 바로 뒤의 `$?`는 0이었다. 이것은 신호를 보낸 kill 자신의 종료 코드이다.
sleep이 TERM 신호(15번)를 받고 끝나서, 부모인 bash가 128 + 신호 번호로 종료 코드를 만들었기 때문에 143이다.
`kill`은 신호를 지정하지 않으면 TERM을 보낸다. `kill -9`로 KILL을 보내면 137이 된다.
`pstree -p`에서 `{apache2}`처럼 중괄호로 표시된 것은 프로세스가 아니라 스레드이다.

프로세스 확인 캡처는 `images/p3-process.png`이다. 순서 1, 2, 5를 담았다.

### p4 문서 편집과 로그

| 순서 | 명령 | 한 일 |
|---|---|---|
| 1 | `cp ~/.bashrc ~/.bashrc.bak`, `nano ~/.bashrc` | 백업을 만들고 맨 끝에 `alias pt='pstree'`를 추가했다. |
| 2 | `diff ~/.bashrc ~/.bashrc.bak`, `source ~/.bashrc`, `type pt` | 추가한 한 줄만 다른 것을 확인하고, 새 창 없이 반영해 별칭이 동작하는 것을 확인했다. |
| 3 | `curl -s -o /dev/null -w '%{http_code}\n' http://localhost/` | 정상 경로와 없는 경로(`/none`)에 요청을 보내 200과 404를 받았다. |
| 4 | `tail -10 /var/log/apache2/access.log \| grep ' 404 '` | 최근 10줄에서 404 줄만 골랐다. |
| 5 | `awk '{print $9}' /var/log/apache2/access.log \| sort \| uniq -c` | 응답 코드별 개수를 셌다. |
| 6 | `sudo journalctl -u apache2 -n 5` | apache2 서비스의 시작·중지 기록을 확인했다. |

`tail -n`은 위치로, `grep`은 내용으로 줄을 고른다. 둘을 파이프로 이으면 최근 기록 안에서만 찾는다.
`grep`의 패턴을 `' 404 '`처럼 공백으로 감싸면 경로에 든 404가 아니라 응답 코드 칸만 걸린다.
저널에는 systemd가 남긴 서비스의 시작·중지가, `access.log`에는 apache가 남긴 요청 한 건당 한 줄이 기록된다.
별칭은 bash가 실행 전에 글자를 바꾸는 것이라 프로세스 트리에 `pt`가 아니라 `pstree`로 나온다.

로그 확인 캡처는 `images/p4-pipe.png`이다.

### p5 웹 서버

| 순서 | 명령 | 한 일 |
|---|---|---|
| 1 | `systemctl is-active apache2`, `sudo ss -ltnp \| grep apache2` | apache2가 실행 중이고 80 포트에서 연결을 기다리는 것을 확인했다. |
| 2 | `sudo mkdir -p /var/www/p5`, `echo ... \| sudo tee /var/www/p5/index.html` | 사이트에서 보여 줄 페이지를 만들었다. |
| 3 | `sudo tee /etc/apache2/sites-available/p5.conf` | 8080 포트용 VirtualHost를 만들고 DocumentRoot와 사이트별 로그 파일을 지정했다. 설정 원본은 `files/p5.conf`이다. |
| 4 | `echo 'Listen 8080' \| sudo tee -a /etc/apache2/ports.conf` | apache가 8080 포트를 열도록 했다. |
| 5 | `sudo a2ensite p5`, `sudo apache2ctl configtest`, `sudo systemctl reload apache2` | 사이트를 켜고 문법을 검사한 뒤 서비스를 끊지 않고 반영했다. |
| 6 | `curl -sS localhost:8080`, `ps -o user,pid,ppid,cmd -C apache2`, `sudo tail -n 3 /var/log/apache2/p5-access.log` | 응답, 부모·자식 프로세스, 접속 기록을 확인했다. |
| 7 | `sudo chmod 600 /var/www/p5/index.html`, `sudo chmod 700 /var/www/p5`, `namei -l` | 403을 두 가지 방법으로 만들고 error.log와 경로별 권한으로 원인 위치를 구분한 뒤 되돌렸다. |
| 8 | `sudo systemctl restart apache2` | 재시작 뒤에도 8080이 열리고 같은 페이지가 나오는 것을 확인했다. |

`Listen`은 포트를 열고, `<VirtualHost *:8080>`은 그 포트로 온 요청을 받을 규칙이다. 둘 중 하나만 있으면 8080은 동작하지 않는다.
`a2ensite`는 `sites-enabled`에 `sites-available`의 설정을 가리키는 링크를 만들고, apache는 `sites-enabled`만 읽는다.
reload 뒤에는 부모(root) PID는 그대로이고 자식(www-data) PID만 바뀌었으며, restart 뒤에는 부모 PID까지 바뀌었다.
같은 403이라도 파일에 읽기(r)가 없으면 error.log에 `AH00132`가, 경로의 디렉터리에 통과(x)가 없으면 `AH00035`가 남는다. 디렉터리의 r은 목록 보기라서 없어도 페이지는 나온다(711은 200, 744는 403).
`localhost`가 IPv6 `::1`로 먼저 연결되어 접속 로그의 주소가 `::1`로 남았다.

웹 서버 확인 캡처는 `images/p5-web-server.png`이다.

### p6 셸 스크립트

| 순서 | 명령 | 한 일 |
|---|---|---|
| 1 | `printf '#!/bin/bash\n...' > hello.sh`, `./hello.sh`, `bash hello.sh`, `chmod u+x` | x 권한이 없으면 `./hello.sh`는 `Permission denied`이고 `bash hello.sh`는 실행되는 것을 확인한 뒤 실행 권한을 줬다. |
| 2 | `dpkg -s apache2 > /dev/null 2>&1`, `echo $?`, `check.sh` | 설치된 패키지는 종료 코드 0, 없는 패키지는 1인 것을 확인하고 `if`로 설치 여부를 판단했다. |
| 3 | `install-apache.sh` 작성, `./install-apache.sh`, `sudo ./install-apache.sh` | root 검사, 설치 여부 판단, 설치, 서비스 시작, 응답 코드 확인을 하는 스크립트를 만들었다. 원본은 `files/install-apache.sh`이다. |
| 4 | `sudo apt-get remove -y apache2`, `dpkg -s`, `dpkg-query -W -f='${Status}\n'` | 지운 뒤에도 스크립트가 "이미 설치됨"으로 판단하는 것을 찾아 판단 조건을 고쳤다. |
| 5 | `sudo ./install-apache.sh`, `systemctl is-active apache2`, `curl -sS localhost:8080` | 스크립트 한 번으로 apache2가 다시 설치되고 200 응답이 나오며, 남아 있던 설정으로 p5 사이트도 복구된 것을 확인했다. |
| 6 | `sudo ./install-apache.sh` | 설치된 상태에서 다시 실행하면 설치를 건너뛰고 같은 결과가 나오는 것을 확인했다. |

스크립트 흐름은 다음과 같다.

```
root인가? ─아니오─▶ 안내 출력, exit 1
   │예
dpkg-query Status가 "install ok installed"? ─예─▶ 설치 건너뜀
   │아니오
apt-get update → apt-get install -y apache2 ─실패─▶ exit 1
   │
systemctl enable --now apache2
   │
curl 응답 코드가 200? ─아니오─▶ exit 1
   │예
완료
```

`./hello.sh`는 커널이 파일을 실행하므로 x가 필요하고, `bash hello.sh`는 bash가 파일을 읽기만 하므로 r만 있으면 된다.
`if`는 뒤에 오는 명령의 종료 코드로 분기한다. 파이프에서 `$?`는 마지막 명령의 종료 코드라서, 특정 명령의 성공 여부는 그 명령을 단독으로 실행해 확인한다.
스크립트 전체를 sudo로 실행하게 하고 첫 단계에서 `id -u`로 막아, 안쪽 명령에는 sudo를 붙이지 않았다.
`apt-get remove`는 설정 파일을 남기고 `purge`는 설정까지 지운다. `remove`를 써서 p5의 `p5.conf`와 `Listen 8080`이 재설치 뒤에도 유지됐다.
`remove apache2`는 apache2 패키지만 지웠고 실행 파일이 든 `apache2-bin`은 `install ok installed`로 남아, 재설치는 90.2 kB 패키지 하나로 끝났다.

스크립트 확인 캡처는 `images/p6-script.png`이다.

## 검증

| 파트 | 검증 방법 | 증빙 |
|---|---|---|
| p1 | `tree` 출력으로 폴더 구조를 확인한다. | `p1-tree.png` |
| p2 | `ls -l` 출력을 권한 변경 전후로 비교한다. | `p2-permission.png` |
| p3 | `ps`로 프로세스를 찾고 `kill`로 종료한 뒤 사라졌는지 확인한다. | `p3-process.png` |
| p4 | `tail`과 파이프로 원하는 줄만 출력한다. | `p4-pipe.png` |
| p5 | `ss`, `curl`, `ps`로 8080 포트·응답·프로세스를 확인하고, restart 뒤에도 같은지 확인한다. | `p5-web-server.png` |
| p6 | 아파치를 지운 뒤 스크립트 한 번으로 다시 설치되는지 확인한다. | `p6-script.png` |

## 정리

파트를 마칠 때마다 무엇을, 왜, 어떻게 확인했는지 3문장과 배운 점을 쓴다.

### p1 정리

WSL2 우분투에서 위치 확인, 이동, 파일과 폴더의 생성, 복사, 이동, 삭제 명령을 익혔다.
이후 파트에서 설정 파일과 로그를 찾고 다루려면 경로를 다루는 감각이 먼저 필요하다.
`~/practice`에 웹 서버 모양의 폴더 구조를 만들고 `tree` 출력이 4 directories, 2 files인 것으로 확인했다.

배운 점은 다음과 같다.

- `mkdir`의 `-p`는 없는 중간 폴더를 함께 만든다.
- `mv`는 같은 명령으로 이동과 이름 변경을 한다.
- `rm`은 휴지통 없이 지우므로 `-i`로 확인하고 지운다.

### p2 정리

파일 권한과 소유자를 확인하고 바꾸는 명령을 익혔다.
웹 서버가 파일을 읽지 못하거나 SSH 키가 거부될 때 권한과 소유자부터 확인해야 하기 때문이다.
`chmod`로 754, 600, 644를 적용하고, `chown`으로 소유자를 root로 바꿨을 때 쓰기가 거부되고 되돌리면 쓰기가 되는 것을 `ls -l`, `echo`, `cat` 출력으로 확인했다.

배운 점은 다음과 같다.

- `ls -l` 권한은 소유자, 그룹, 그 외 사용자 순으로 세 글자씩 읽는다.
- 사용자는 소유자, 그룹, 그 외 중 해당하는 한 칸의 권한만 적용받는다.
- `chown`은 권한 숫자를 바꾸지 않고 소유자와 그룹만 바꾼다.

### p3 정리

apt로 패키지를 설치·삭제하고, 명령어를 찾고, 프로세스를 찾고 종료하는 방법을 익혔다.
서비스가 멈추거나 응답하지 않을 때 프로세스가 떠 있는지, 누가 띄웠는지, 어떻게 끝났는지부터 확인해야 하기 때문이다.
`ps -f`와 `pstree -p`로 같은 PID와 부모를 찾고, `kill` 뒤 사라진 것을 확인하고, `wait`로 회수한 종료 코드 143을 해석했다.

배운 점은 다음과 같다.

- `kill`은 프로세스를 끝내는 명령이 아니라 신호를 보내는 명령이고, 기본 신호는 TERM(15)이다.
- `$?`는 바로 앞 명령의 종료 코드라서, 백그라운드 작업의 종료 코드는 `wait`로 회수한 뒤 확인한다.
- 신호로 끝난 프로세스의 종료 코드는 bash가 128 + 신호 번호로 만든다.

### p4 정리

설정 파일을 백업하고 고쳐 반영하는 방법과, 웹 서버의 접속 로그와 서비스 저널을 읽는 방법을 익혔다.
설정을 바꾸다 망가뜨렸을 때 되돌리고, 장애가 나면 로그에서 최근 기록을 골라 원인을 찾아야 하기 때문이다.
`diff`로 바뀐 줄을 확인했고, 직접 보낸 요청이 `tail`, `grep`, `awk`의 결과에 나오는지로 로그 읽기를 확인했다.

배운 점은 다음과 같다.

- 설정 파일은 고치기 전에 백업하고 `diff`로 바뀐 줄만 있는지 확인한다.
- `.bashrc`는 서비스가 아니라 셸이 시작할 때 읽는 스크립트라 `source`로 반영한다.
- 로그 숫자가 예상과 다르면 시각 칸을 출력해 언제 생긴 기록인지 확인한다.

### p5 정리

apache에 8080 포트용 사이트를 직접 구성하고, 포트·응답·프로세스·로그를 층마다 확인하고, 권한 때문에 생기는 403의 원인 위치를 구분하는 방법을 익혔다.
웹 서버가 응답하지 않을 때 설정, 포트, 응답, 기록 중 어느 층에서 끊겼는지 차례로 좁혀야 하고, 403은 파일뿐 아니라 경로 전체의 권한을 봐야 하기 때문이다.
`configtest`의 Syntax OK, `ss`의 `*:8080`, `curl`의 페이지 내용, `ps`의 root 부모와 www-data 자식, `p5-access.log`의 200·404 줄로 확인했고, restart 뒤에도 같은 결과가 나오는 것을 확인했다.

배운 점은 다음과 같다.

- 설정은 `configtest`로 검사한 뒤 반영한다. reload는 부모를 유지하고 자식만 바꾸며, restart는 부모까지 새로 띄운다.
- curl과 access.log는 403이라는 결과만 보여 주고, 원인은 error.log와 `namei -l`로 찾는다.
- 웹 서버가 파일을 보여 주려면 파일의 r과 경로에 있는 모든 디렉터리의 x가 필요하다.

### p6 정리

p5에서 손으로 한 apache 설치와 실행을 셸 스크립트 하나로 재현하고, 이미 설치된 상태에서 다시 실행해도 안전하게 만들었다.
같은 서버를 여러 번 만들거나 복구할 때 손 작업은 빠뜨리기 쉽고, 나중에 EC2 user data나 CI/CD에서 같은 설치를 자동으로 돌려야 하기 때문이다.
apache2를 `apt-get remove`로 지운 뒤 `sudo ./install-apache.sh` 한 번으로 재설치·`active`·200 응답·8080 페이지가 나오는 것을 확인했고, 다시 실행하면 설치를 건너뛰는 것을 확인했다.

배운 점은 다음과 같다.

- 스크립트는 명령의 종료 코드로 다음 단계를 판단하고, 실패하면 `exit 1`로 멈춘다.
- 판단 기준은 실제 상태와 일치해야 한다. dpkg에 기록이 있다는 것과 설치되어 있다는 것은 다르다.
- 이미 원하는 상태면 아무것도 바꾸지 않도록 만들면(멱등성) 여러 번 실행해도 안전하다.

### 3단계 정리

디렉터리와 파일: `pwd`, `cd`, `ls`로 위치를 확인하고 `mkdir`, `touch`, `cp`, `mv`, `rm`으로 파일과 폴더를 만들고 옮기고 지웠다.
권한: `ls -l`의 권한을 소유자, 그룹, 그 외 사용자 순으로 읽고 `chmod`와 `chown`으로 바꿔 접근이 달라지는 것을 확인했다.
apt: `apt update`로 목록을 받고 `install`과 `remove`로 cowsay를 설치하고 지워 실행 여부로 확인했다.

### 문제 해결 기록

#### p1 캡처 파일 이름

- 증상: 캡처가 `00-basicsimagesp1-tree.png`로 저장됐다.
- 원인: 저장할 때 경로가 파일 이름에 붙어 들어갔다.
- 해결: `mv`로 이름을 `p1-tree.png`로 바꿨다.
- 배운 점: 증빙을 저장한 뒤 파일 이름을 바로 확인한다.

#### p1 git mv 오류

- 증상: `git mv` 실행 결과로 `fatal: bad source`가 나왔다.
- 원인: 이름 변경이 이미 끝난 뒤 같은 명령이 다시 실행된 것으로 보인다.
- 해결: `ls`와 `git status`로 새 이름의 파일이 있는 것을 확인했다.
- 배운 점: 오류가 나면 먼저 현재 상태를 확인한다.

#### p1 줄바꿈 차이

- 증상: WSL의 `git status`에 손대지 않은 파일 9개가 modified로 나왔다.
- 원인: 윈도우에서 만든 파일의 CRLF 줄 끝을 WSL git이 수정으로 봤다.
- 해결: `git config --global core.autocrlf input`을 설정했다.
- 배운 점: `git diff --ignore-cr-at-eol --stat`으로 줄 끝 차이만 있는지 확인할 수 있다.

#### p1 WSL git push 인증

- 증상: WSL에서 `git push`를 하자 `Password authentication is not supported` 오류가 났다.
- 원인: GitHub은 비밀번호 push를 받지 않고, WSL git에는 저장된 로그인 정보가 없었다.
- 해결: 윈도우의 `ucrt64/bin/git-credential-manager.exe`를 WSL git의 `credential.helper`로 지정했다.
- 배운 점: 설치 경로는 짐작하지 말고 `Get-ChildItem -Recurse -Filter`로 찾는다.

#### p4 저널에 apache2 기록이 없음

- 증상: `sudo journalctl -u apache2 -n 5`가 `-- No entries --`를 출력했다. apache2는 실행 중이었다.
- 원인: WSL의 시계가 계속 바뀌어 `systemd-resolved`의 `Clock change detected` 줄이 저널을 채웠다. 용량 한도 때문에 오래된 기록부터 지워져, 20:28의 apache2 시작 기록이 남아 있지 않았다. 저널의 가장 오래된 기록이 21:46이었다.
- 해결: `sudo systemctl restart apache2`로 새 기록을 만들고 바로 확인했다. 시계 변경 자체의 원인은 확인하지 못했다.
- 배운 점: 기록이 없을 때는 대상만 보지 말고 저널 전체의 가장 오래된 기록과 반복되는 줄을 먼저 본다. `systemctl status`의 `journal has been rotated` 안내가 단서였다.

#### p6 지운 패키지를 설치됨으로 판단

- 증상: `sudo apt-get remove -y apache2` 뒤 `systemctl is-active apache2`는 `inactive`였는데, `check.sh`는 `apache2 설치됨`을 출력했다.
- 원인: `remove`는 설정 파일을 남겨 패키지 상태가 `deinstall ok config-files`가 됐고, `dpkg -s`는 이 상태에서도 종료 코드 0을 반환했다. 처음 `dpkg -s apache2 | head -3` 뒤의 `echo $?`는 `head`의 종료 코드라서 판단 근거가 되지 못했고, 파이프 없이 다시 실행해 0을 확인했다.
- 해결: 조건을 `dpkg-query -W -f='${Status}' "$PKG" 2>/dev/null | grep -q "install ok installed"`로 바꿨다. 이후 스크립트가 `[1/3] apache2 설치 시작`으로 재설치했다.
- 배운 점: 스크립트로 검증하기 전에 판단 기준이 되는 상태를 명령 단독으로 먼저 확인한다.
