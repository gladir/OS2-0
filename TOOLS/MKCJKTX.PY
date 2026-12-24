# MKCJKTX.PY - textes japonais, chinois et coreens du programme
# d'installation d'OS2-Zero (INSTALL.PAS).
#
#   python3 TOOLS/MKCJKTX.PY
#
# L'assistant d'installation ecrit ses textes en six langues dans
# INSTALL.PAS : L('francais', 'anglais', 'allemand', 'espagnol',
# 'italien', 'albanais'). Pour le japonais (SET LANGUAGE=JP, page de codes
# 932, Shift-JIS), le chinois simplifie (CN, page 1381, GB 2312) et le
# coreen (KR, page 949, KS X 1001), ainsi que pour le russe (RU, page 866)
# et l'arabe (AR, page 864 : formes de presentation en ordre visuel, mises
# en forme par TOOLS/CP864.PY), le roumain (RO, page 852, table RO), ainsi
# que le portugais (PT), le suedois (SE) et le danois (DK) (page 850,
# table PSD), L
# cherche le texte anglais dans la
# fonction CjkText, ecrite par cet outil entre les lignes
#   { --- debut des textes CJK (TOOLS/MKCJKTX.PY) --- }
#   { --- fin des textes CJK --- }
# de INSTALL.PAS. Les textes sont donnes ici en UTF-8 et ecrits dans le
# source Pascal en octets de leur page de codes (#$xx) : le source reste en
# ASCII et la construction n'a pas besoin de Python. Un % dans le texte
# anglais remplace une partie variable (nom de systeme de fichiers,
# langue), reprise a la place du % de la traduction.
#
# L'outil verifie que chaque texte anglais de INSTALL.PAS a sa traduction
# (sinon l'assistant l'affiche en anglais) et qu'une chaine ne depasse pas
# 255 octets.
#
# Les trente-quatre autres langues (bengali a vietnamien, numeros 15 a 46 ;
# irlandais 47 et maltais 48, demande 162)
# ont leurs textes dans TOOLS/TRAD/*.TXT, ecrits dans INSTALL.PAS par
# TOOLS/MKLANGS.PY (fonction NxText).
import os, re, sys, importlib.machinery

SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'INSTALL.PAS')

# anglais, japonais, chinois, coreen
T = [
 ('Country', '国', '国家', '국가'),
 ('Keyboard', 'キーボード', '键盘', '키보드'),
 ('Language', '言語', '语言', '언어'),
 ('Mouse', 'マウス', '鼠标', '마우스'),
 ('Serial Device Support', 'シリアル装置サポート', '串行设备支持', '직렬 장치 지원'),
 ('Primary Display', '1次ディスプレイ', '主显示器', '기본 디스플레이'),
 ('Secondary Display', '2次ディスプレイ', '辅助显示器', '보조 디스플레이'),
 ('Advanced Power Management', '拡張電源管理 (APM)', '高级电源管理 (APM)', '고급 전원 관리 (APM)'),
 ('PCMCIA Support', 'PCMCIA サポート', 'PCMCIA 支持', 'PCMCIA 지원'),
 ('CD-ROM Device Support', 'CD-ROM 装置サポート', 'CD-ROM 设备支持', 'CD-ROM 장치 지원'),
 ('Printer', 'プリンター', '打印机', '프린터'),
 ('Multimedia Device Support', 'マルチメディア装置サポート', '多媒体设备支持', '멀티미디어 장치 지원'),
 ('SCSI Adapter Support', 'SCSI アダプター・サポート', 'SCSI 适配器支持', 'SCSI 어댑터 지원'),
 ('No Support Installed', 'サポートなし', '未安装支持', '지원 설치 안 됨'),
 ('PS/2 (tm) Style Pointing Device', 'PS/2 (tm) 型マウス', 'PS/2 (tm) 型指点设备', 'PS/2 (tm) 형 포인팅 장치'),
 ('No Mouse', 'マウスなし', '无鼠标', '마우스 없음'),
 ('colors', '色', '色', '색'),
 ('None', 'なし', '无', '없음'),
 ('Support Installed', 'サポートあり', '已安装支持', '지원 설치됨'),
 ('Other', 'その他', '其他', '기타'),
 ('No printers attached', 'プリンターなし', '未连接打印机', '연결된 프린터 없음'),
 ('Automatic detection', '自動検出', '自动检测', '자동 감지'),
 ('OS/2-0 Installation', 'OS/2-0 インストール', 'OS/2-0 安装', 'OS/2-0 설치'),
 ('Back', '戻る', '上一步', '뒤로'),
 ('Help', 'ヘルプ', '帮助', '도움말'),
 ('Extended', '拡張', '扩展', '확장'),
 ('Free space', '空き領域', '可用空间', '빈 공간'),
 ('startable', '起動可能', '可启动', '시동 가능'),
 ('Cancel', '取消', '取消', '취소'),
 ('Welcome', 'ようこそ', '欢迎', '환영합니다'),
 ('System Configuration', 'システム構成', '系统配置', '시스템 구성'),
 ('Hard Disk Partitioning', 'ハードディスクの区画分け', '硬盘分区', '하드 디스크 분할'),
 ('Formatting', 'フォーマット', '格式化', '포맷'),
 ('Select Components', 'コンポーネントの選択', '选择组件', '구성 요소 선택'),
 ('Transferring Files', 'ファイルの転送', '传送文件', '파일 전송'),
 ('Installation Complete', 'インストール完了', '安装完成', '설치 완료'),
 ('Easy Installation', '簡易インストール', '简易安装', '간편 설치'),
 ('Advanced Installation', '拡張インストール', '高级安装', '고급 설치'),
 ('Exit', '終了', '退出', '종료'),
 ('Create', '作成', '创建', '만들기'),
 ('Delete', '削除', '删除', '삭제'),
 ('Install on this partition', 'この区画にインストール', '安装到此分区', '이 파티션에 설치'),
 ('Next disk', '次のディスク', '下一个磁盘', '다음 디스크'),
 ('HPFS - High Performance File System (recommended)', 'HPFS - 高性能ファイル・システム (推奨)',
  'HPFS - 高性能文件系统 (推荐)', 'HPFS - 고성능 파일 시스템 (권장)'),
 ('NTFS - shared with Windows and Linux (NTFS.IFS)', 'NTFS - Windows や Linux と共用 (NTFS.IFS)',
  'NTFS - 与 Windows 和 Linux 共享 (NTFS.IFS)', 'NTFS - Windows, Linux 와 공유 (NTFS.IFS)'),
 ('FAT32 - readable everywhere: DOS, Windows, Linux (FAT32.IFS)', 'FAT32 - DOS, Windows, Linux で読める (FAT32.IFS)',
  'FAT32 - DOS, Windows, Linux 均可读取 (FAT32.IFS)', 'FAT32 - DOS, Windows, Linux 에서 읽기 가능 (FAT32.IFS)'),
 ('Do not format: keep the existing files (HPFS, NTFS, FAT32)', 'フォーマットしない: 既存のファイルを残す (HPFS, NTFS, FAT32)',
  '不格式化: 保留现有文件 (HPFS, NTFS, FAT32)', '포맷하지 않음: 기존 파일 유지 (HPFS, NTFS, FAT32)'),
 ('Format', 'フォーマット', '格式化', '포맷'),
 ('Base system and Presentation Manager', '基本システムと Presentation Manager', '基本系统和 Presentation Manager',
  '기본 시스템과 Presentation Manager'),
 ('Desktop (Workplace Shell) and LaunchPad', 'デスクトップ (Workplace Shell) と LaunchPad',
  '桌面 (Workplace Shell) 和 LaunchPad', '바탕 화면 (Workplace Shell) 과 LaunchPad'),
 ('Utilities (ATTRIB, XCOPY, EDLIN...)', 'ユーティリティー (ATTRIB, XCOPY, EDLIN...)', '实用程序 (ATTRIB, XCOPY, EDLIN...)',
  '유틸리티 (ATTRIB, XCOPY, EDLIN...)'),
 ('Library test programs (TEST*.EXE)', 'ライブラリーのテスト・プログラム (TEST*.EXE)', '库测试程序 (TEST*.EXE)',
  '라이브러리 시험 프로그램 (TEST*.EXE)'),
 ('Virtual disk in memory (4 MB)', 'メモリー上の仮想ディスク (4 MB)', '内存虚拟磁盘 (4 MB)', '메모리 가상 디스크 (4 MB)'),
 ('Games and leisure (Klondike, Chess, Astromancie, Onirologie...)', 'ゲームとレジャー (Klondike, Chess, Astromancie...)',
  '游戏和休闲 (Klondike, Chess, Astromancie...)', '게임과 여가 (Klondike, Chess, Astromancie...)'),
 ('Multimedia (Digital Audio, MP3 Player, Notator, sound cards)', 'マルチメディア (Digital Audio, MP3, Notator, サウンド・カード)',
  '多媒体 (Digital Audio, MP3, Notator, 声卡)', '멀티미디어 (Digital Audio, MP3, Notator, 사운드 카드)'),
 ('TCP/IP networking (PRO/1000, PCnet ; Outlink, SMB network drives, PING)',
  'TCP/IP ネットワーク (PRO/1000, PCnet ; Outlink, SMB, PING)', 'TCP/IP 网络 (PRO/1000, PCnet ; Outlink, SMB, PING)',
  'TCP/IP 네트워크 (PRO/1000, PCnet ; Outlink, SMB, PING)'),
 ('Install', 'インストール', '安装', '설치'),
 ('Restart', '再始動', '重新启动', '다시 시작'),
 ('Welcome to OS/2-0', 'OS/2-0 へようこそ', '欢迎使用 OS/2-0', 'OS/2-0 에 오신 것을 환영합니다'),
 ('This program installs OS/2-0 on a hard disk of your computer. OS/2-0 will then start from the hard disk, without the CD-ROM.',
  'このプログラムは OS/2-0 をコンピューターのハードディスクにインストールします。その後 OS/2-0 は CD-ROM なしでハードディスクから起動します。',
  '本程序将 OS/2-0 安装到计算机的硬盘上。之后 OS/2-0 将从硬盘启动，不再需要 CD-ROM。',
  '이 프로그램은 OS/2-0 을 컴퓨터의 하드 디스크에 설치합니다. 그 후 OS/2-0 은 CD-ROM 없이 하드 디스크에서 시동됩니다.'),
 ('Easy Installation: OS/2-0 uses the first hard disk (existing HPFS partition or all the free space) and the default choices. Advanced Installation: you partition the disk and choose the formatting and the components.',
  '簡易インストール: 最初のハードディスク (既存の HPFS 区画か空き領域全体) と省略時の選択を使います。拡張インストール: 区画分け、フォーマット、コンポーネントを自分で選びます。',
  '简易安装: 使用第一个硬盘 (现有 HPFS 分区或全部可用空间) 和默认选项。高级安装: 由您分区并选择格式化方式和组件。',
  '간편 설치: 첫 번째 하드 디스크 (기존 HPFS 파티션 또는 모든 빈 공간) 와 기본 선택을 사용합니다. 고급 설치: 디스크를 직접 분할하고 포맷과 구성 요소를 선택합니다.'),
 ('No IDE or SATA hard disk was found.', 'IDE または SATA のハードディスクが見つかりません。', '未找到 IDE 或 SATA 硬盘。',
  'IDE 또는 SATA 하드 디스크를 찾을 수 없습니다.'),
 ('If the following hardware and country choices are correct, select OK. To change a choice, select the icon next to it.',
  '以下のハードウェアと国の選択が正しければ OK を選択してください。変更するには、その横のアイコンを選択します。',
  '如果以下硬件和国家选项正确，请选择 OK。要更改选项，请选择旁边的图标。',
  '아래의 하드웨어와 국가 선택이 맞으면 OK 를 선택하십시오. 바꾸려면 옆의 아이콘을 선택하십시오.'),
 ('Locale', '地域', '区域', '지역'),
 ('System', 'システム', '系统', '시스템'),
 ('Currently Installed Peripherals', '現在の周辺装置', '当前安装的外围设备', '현재 설치된 주변 장치'),
 ('Select the partition where OS/2-0 is to be installed. To create an HPFS partition, select a free space, enter its size in MB and select Create.',
  'OS/2-0 をインストールする区画を選択してください。HPFS 区画を作るには、空き領域を選び、サイズ (MB) を入力して「作成」を選択します。',
  '请选择要安装 OS/2-0 的分区。要创建 HPFS 分区，请选择可用空间，输入大小 (MB) 并选择“创建”。',
  'OS/2-0 을 설치할 파티션을 선택하십시오. HPFS 파티션을 만들려면 빈 공간을 고르고 크기 (MB) 를 입력한 뒤 만들기를 선택하십시오.'),
 ('No IDE or SATA hard disk.', 'IDE/SATA ハードディスクなし。', '没有 IDE 或 SATA 硬盘。', 'IDE/SATA 하드 디스크 없음.'),
 ('Disk ', 'ディスク ', '磁盘 ', '디스크 '),
 ('Partition / type / drive / size', '区画 / 種類 / ドライブ / サイズ', '分区 / 类型 / 驱动器 / 大小', '파티션 / 종류 / 드라이브 / 크기'),
 ('Size (MB):', 'サイズ (MB):', '大小 (MB):', '크기 (MB):'),
 ('Selected partition: ', '選択された区画: ', '所选分区: ', '선택한 파티션: '),
 ('disk ', 'ディスク ', '磁盘 ', '디스크 '),
 ('File system:', 'ファイル・システム:', '文件系统:', '파일 시스템:'),
 ('Volume label:', 'ボリューム・ラベル:', '卷标:', '볼륨 레이블:'),
 ('Warning: formatting erases all the data on the partition.', '警告: フォーマットすると区画のデータはすべて消去されます。',
  '警告: 格式化将清除分区上的所有数据。', '경고: 포맷하면 파티션의 모든 데이터가 지워집니다.'),
 ('Select the OS/2-0 components to install on drive ', 'インストールする OS/2-0 コンポーネントを選択 - ドライブ ',
  '选择要安装的 OS/2-0 组件 - 驱动器 ', '설치할 OS/2-0 구성 요소 선택 - 드라이브 '),
 ('Space needed: ', '必要な容量: ', '所需空间: ', '필요한 공간: '),
 ('Space available: ', '空き容量: ', '可用空间: ', '사용 가능한 공간: '),
 ('Transferring files to your hard disk.', 'ハードディスクにファイルを転送しています。', '正在将文件传送到硬盘。',
  '하드 디스크로 파일을 전송하고 있습니다.'),
 ('Please wait...', 'お待ちください...', '请稍候...', '잠시 기다리십시오...'),
 ('Current File:', '現在のファイル:', '当前文件:', '현재 파일:'),
 ('The installation failed.', 'インストールに失敗しました。', '安装失败。', '설치에 실패했습니다.'),
 ('The installation of OS/2-0 is complete.', 'OS/2-0 のインストールが完了しました。', 'OS/2-0 安装完成。',
  'OS/2-0 설치가 끝났습니다.'),
 (' files copied (', ' 個のファイルをコピー (', ' 个文件已复制 (', ' 개 파일 복사됨 ('),
 ('The hard disk now starts OS/2-0: the % partition will be drive C:.',
  'これでハードディスクから OS/2-0 が起動します。% 区画がドライブ C: になります。',
  '现在硬盘将启动 OS/2-0: % 分区将成为驱动器 C:。',
  '이제 하드 디스크에서 OS/2-0 이 시동됩니다. % 파티션이 드라이브 C: 가 됩니다.'),
 ('Remove the CD-ROM from the drive, then select Restart. The language (%) and the other settings can be changed later in System Setup.',
  'CD-ROM を取り出してから「再始動」を選択してください。言語 (%) などの設定は後でシステム設定で変更できます。',
  '请取出 CD-ROM，然后选择“重新启动”。语言 (%) 和其他设置以后可在系统设置中更改。',
  'CD-ROM 을 꺼낸 뒤 다시 시작을 선택하십시오. 언어 (%) 와 다른 설정은 나중에 시스템 설정에서 바꿀 수 있습니다.'),
 ('The partition table is full.', '区画テーブルがいっぱいです。', '分区表已满。', '파티션 표가 꽉 찼습니다.'),
 ('A partition needs at least 16 MB.', '区画には 16 MB 以上必要です。', '分区至少需要 16 MB。', '파티션은 16 MB 이상이어야 합니다.'),
 ('Disk write error.', 'ディスク書き込みエラー。', '磁盘写入错误。', '디스크 쓰기 오류.'),
 ('Select a free space first.', '先に空き領域を選択してください。', '请先选择可用空间。', '먼저 빈 공간을 선택하십시오.'),
 ('Delete partition ', '区画を削除: ', '删除分区 ', '파티션 삭제: '),
 ('All its data will be lost.', 'データはすべて失われます。', '其中所有数据都将丢失。', '모든 데이터가 없어집니다.'),
 ('The start of the disk must be free (2 MB) for the OS/2-0 boot area: delete and create the partitions again.',
  'OS/2-0 のブート領域のためディスクの先頭 (2 MB) を空ける必要があります。区画を削除して作り直してください。',
  '磁盘开头 (2 MB) 必须留给 OS/2-0 引导区: 请删除并重新创建分区。',
  'OS/2-0 부트 영역을 위해 디스크 앞부분 (2 MB) 이 비어 있어야 합니다. 파티션을 지우고 다시 만드십시오.'),
 ('Select an HPFS (07h) partition, or create one in a free space.', 'HPFS (07h) 区画を選択するか、空き領域に作成してください。',
  '请选择 HPFS (07h) 分区，或在可用空间中创建一个。', 'HPFS (07h) 파티션을 선택하거나 빈 공간에 만드십시오.'),
 ('Formatting failed (error ', 'フォーマットに失敗しました (エラー ', '格式化失败 (错误 ', '포맷 실패 (오류 '),
 ('No free space on the first hard disk: use the Advanced Installation.', '最初のハードディスクに空き領域がありません。拡張インストールを使ってください。',
  '第一个硬盘没有可用空间: 请使用高级安装。', '첫 번째 하드 디스크에 빈 공간이 없습니다. 고급 설치를 사용하십시오.'),
 (' not found on the CD-ROM.', ' が CD-ROM にありません。', ' 在 CD-ROM 上找不到。', ' 이(가) CD-ROM 에 없습니다.'),
 ('The boot area (start of the disk) is too small.', 'ブート領域 (ディスクの先頭) が小さすぎます。', '引导区 (磁盘开头) 太小。',
  '부트 영역 (디스크 앞부분) 이 너무 작습니다.'),
 (' cannot be read.', ' を読み取れません。', ' 无法读取。', ' 을(를) 읽을 수 없습니다.'),
 ('Cannot copy ', 'コピーできません: ', '无法复制 ', '복사할 수 없음: '),
 ('The disk is full or cannot be written: ', 'ディスクがいっぱいか書き込めません: ', '磁盘已满或无法写入: ',
  '디스크가 꽉 찼거나 쓸 수 없습니다: '),
 ('Cannot write CONFIG.SYS.', 'CONFIG.SYS を書き込めません。', '无法写入 CONFIG.SYS。', 'CONFIG.SYS 를 쓸 수 없습니다.'),
 ('Disk boot area', 'ディスクのブート領域', '磁盘引导区', '디스크 부트 영역'),
 ('Select the icon or the title of a choice to see its values; the fields with arrows change with the arrows. The language becomes SET LANGUAGE= in CONFIG.SYS.',
  'アイコンか見出しを選ぶと値が表示されます。矢印のある欄は矢印で変わります。言語は CONFIG.SYS の SET LANGUAGE= になります。',
  '选择图标或标题可查看其值; 带箭头的栏用箭头更改。语言将写入 CONFIG.SYS 的 SET LANGUAGE=。',
  '아이콘이나 제목을 고르면 값이 보입니다. 화살표가 있는 칸은 화살표로 바꿉니다. 언어는 CONFIG.SYS 의 SET LANGUAGE= 가 됩니다.'),
 ('OS/2-0 is installed on an HPFS (07h) primary partition. The first 4 MB of the disk stay free for the boot area (OS2LDR, OS2KRNL, HPFS.IFS).',
  'OS/2-0 は HPFS (07h) 基本区画にインストールされます。ディスクの先頭 4 MB はブート領域 (OS2LDR, OS2KRNL, HPFS.IFS) 用に空けておきます。',
  'OS/2-0 安装在 HPFS (07h) 主分区上。磁盘开头 4 MB 留作引导区 (OS2LDR, OS2KRNL, HPFS.IFS)。',
  'OS/2-0 은 HPFS (07h) 기본 파티션에 설치됩니다. 디스크 앞 4 MB 는 부트 영역 (OS2LDR, OS2KRNL, HPFS.IFS) 으로 비워 둡니다.'),
 ('HPFS, the OS/2 file system, is the default. NTFS makes it easier to share files with Windows and Linux; OS/2-0 starts from either. Do not format: reinstall and keep the files.',
  '省略時は OS/2 のファイル・システム HPFS です。NTFS は Windows や Linux とファイルを共用しやすくなります。どちらからでも起動できます。フォーマットしない: ファイルを残して再インストール。',
  '默认使用 OS/2 文件系统 HPFS。NTFS 便于与 Windows 和 Linux 共享文件; 两者都可启动 OS/2-0。不格式化: 重新安装并保留文件。',
  '기본은 OS/2 파일 시스템인 HPFS 입니다. NTFS 는 Windows, Linux 와 파일을 나누기 쉽습니다. 둘 다 시동됩니다. 포맷하지 않음: 파일을 두고 다시 설치.'),
 ('Use the mouse, or Tab and Enter.', 'マウス、または Tab と Enter を使ってください。', '请使用鼠标，或 Tab 和 Enter 键。',
  '마우스나 Tab 과 Enter 를 사용하십시오.'),
 ('Exit the installation and restart the computer?', 'インストールを終了してコンピューターを再始動しますか?',
  '退出安装并重新启动计算机吗?', '설치를 끝내고 컴퓨터를 다시 시작하시겠습니까?'),
 ('Format the partition? All its data will be lost.', '区画をフォーマットしますか? データはすべて失われます。',
  '格式化此分区吗? 其中所有数据都将丢失。', '파티션을 포맷하시겠습니까? 모든 데이터가 없어집니다.'),
 ('Formatting, please wait...', 'フォーマット中です。お待ちください...', '正在格式化，请稍候...', '포맷 중입니다. 잠시 기다리십시오...'),
]

# anglais -> (russe, arabe)
RA = {
 'Country': ('Страна', 'البلد'),
 'Keyboard': ('Клавиатура', 'لوحة المفاتيح'),
 'Language': ('Язык', 'اللغة'),
 'Mouse': ('Мышь', 'الفأرة'),
 'Serial Device Support': ('Поддержка последовательных устройств', 'دعم الأجهزة التسلسلية'),
 'Primary Display': ('Основной дисплей', 'الشاشة الأساسية'),
 'Secondary Display': ('Дополнительный дисплей', 'الشاشة الثانوية'),
 'Advanced Power Management': ('Управление питанием APM', 'إدارة الطاقة المتقدمة'),
 'PCMCIA Support': ('Поддержка PCMCIA', 'دعم PCMCIA'),
 'CD-ROM Device Support': ('Поддержка устройств CD-ROM', 'دعم أجهزة CD-ROM'),
 'Printer': ('Принтер', 'الطابعة'),
 'Multimedia Device Support': ('Поддержка мультимедиа-устройств', 'دعم أجهزة الوسائط المتعددة'),
 'SCSI Adapter Support': ('Поддержка адаптеров SCSI', 'دعم محولات SCSI'),
 'No Support Installed': ('Поддержка не установлена', 'لم يتم تثبيت الدعم'),
 'PS/2 (tm) Style Pointing Device': ('Указывающее устройство типа PS/2 (tm)', 'جهاز تأشير من نوع PS/2 (tm)'),
 'No Mouse': ('Без мыши', 'بدون فأرة'),
 'colors': ('цветов', 'لون'),
 'None': ('Нет', 'لا شيء'),
 'Support Installed': ('Поддержка установлена', 'تم تثبيت الدعم'),
 'Other': ('Другое', 'أخرى'),
 'No printers attached': ('Принтеры не подключены', 'لا توجد طابعات متصلة'),
 'Automatic detection': ('Автоматическое определение', 'الكشف التلقائي'),
 'OS/2-0 Installation': ('Установка OS/2-0', 'تثبيت OS/2-0'),
 'Back': ('Назад', 'رجوع'),
 'Help': ('Справка', 'تعليمات'),
 'Extended': ('Расширенный', 'ممتد'),
 'Free space': ('Свободное место', 'مساحة حرة'),
 'startable': ('загрузочный', 'قابل للتشغيل'),
 'Cancel': ('Отмена', 'إلغاء'),
 'Welcome': ('Добро пожаловать', 'مرحبا'),
 'System Configuration': ('Конфигурация системы', 'تكوين النظام'),
 'Hard Disk Partitioning': ('Разбиение жесткого диска', 'تقسيم القرص الصلب'),
 'Formatting': ('Форматирование', 'التهيئة'),
 'Select Components': ('Выбор компонентов', 'تحديد المكونات'),
 'Transferring Files': ('Копирование файлов', 'نقل الملفات'),
 'Installation Complete': ('Установка завершена', 'اكتمل التثبيت'),
 'Easy Installation': ('Простая установка', 'التثبيت السهل'),
 'Advanced Installation': ('Расширенная установка', 'التثبيت المتقدم'),
 'Exit': ('Выход', 'خروج'),
 'Create': ('Создать', 'إنشاء'),
 'Delete': ('Удалить', 'حذف'),
 'Install on this partition': ('Установить в этот раздел', 'التثبيت على هذا القسم'),
 'Next disk': ('Следующий диск', 'القرص التالي'),
 'HPFS - High Performance File System (recommended)': ('HPFS - высокопроизводительная файловая система (рекомендуется)', 'HPFS - نظام ملفات عالي الأداء (موصى به)'),
 'NTFS - shared with Windows and Linux (NTFS.IFS)': ('NTFS - общая с Windows и Linux (NTFS.IFS)', 'NTFS - مشترك مع Windows و Linux (NTFS.IFS)'),
 'FAT32 - readable everywhere: DOS, Windows, Linux (FAT32.IFS)': ('FAT32 - читается везде: DOS, Windows, Linux (FAT32.IFS)', 'FAT32 - مقروء في كل مكان: DOS و Windows و Linux (FAT32.IFS)'),
 'Do not format: keep the existing files (HPFS, NTFS, FAT32)': ('Не форматировать: сохранить файлы (HPFS, NTFS, FAT32)', 'بدون تهيئة: الإبقاء على الملفات الموجودة (HPFS، NTFS، FAT32)'),
 'Format': ('Форматировать', 'تهيئة'),
 'Base system and Presentation Manager': ('Базовая система и Presentation Manager', 'النظام الأساسي و Presentation Manager'),
 'Desktop (Workplace Shell) and LaunchPad': ('Рабочий стол (Workplace Shell) и LaunchPad', 'سطح المكتب (Workplace Shell) و LaunchPad'),
 'Utilities (ATTRIB, XCOPY, EDLIN...)': ('Утилиты (ATTRIB, XCOPY, EDLIN...)', 'الأدوات المساعدة (ATTRIB، XCOPY، EDLIN...)'),
 'Library test programs (TEST*.EXE)': ('Тестовые программы библиотек (TEST*.EXE)', 'برامج اختبار المكتبات (TEST*.EXE)'),
 'Virtual disk in memory (4 MB)': ('Виртуальный диск в памяти (4 МБ)', 'قرص افتراضي في الذاكرة (4 MB)'),
 'Games and leisure (Klondike, Chess, Astromancie, Onirologie...)': ('Игры и досуг (Клондайк, Шахматы, Астромантия, Онирология...)', 'الألعاب والتسلية (كلوندايك، الشطرنج، التنجيم، تفسير الأحلام...)'),
 'Multimedia (Digital Audio, MP3 Player, Notator, sound cards)': ('Мультимедиа (Цифровое аудио, MP3-плеер, Notator, звуковые карты)', 'الوسائط المتعددة (الصوت الرقمي، مشغل MP3، Notator، بطاقات الصوت)'),
 'TCP/IP networking (PRO/1000, PCnet ; Outlink, SMB network drives, PING)': ('Сеть TCP/IP (PRO/1000, PCnet; Outlink, сетевые диски SMB, PING)', 'شبكة TCP/IP (PRO/1000، PCnet، Outlink، محركات أقراص شبكة SMB، PING)'),
 'Install': ('Установить', 'تثبيت'),
 'Restart': ('Перезагрузить', 'إعادة التشغيل'),
 'Welcome to OS/2-0': ('Добро пожаловать в OS/2-0', 'مرحبا بك في OS/2-0'),
 'This program installs OS/2-0 on a hard disk of your computer. OS/2-0 will then start from the hard disk, without the CD-ROM.': ('Эта программа устанавливает OS/2-0 на жесткий диск вашего компьютера. Затем OS/2-0 будет запускаться с жесткого диска, без компакт-диска.', 'يقوم هذا البرنامج بتثبيت OS/2-0 على قرص صلب في حاسوبك. وبعد ذلك يبدأ OS/2-0 من القرص الصلب دون القرص المضغوط.'),
 'Easy Installation: OS/2-0 uses the first hard disk (existing HPFS partition or all the free space) and the default choices. Advanced Installation: you partition the disk and choose the formatting and the components.': ('Простая установка: OS/2-0 использует первый жесткий диск (имеющийся раздел HPFS или все свободное место) и стандартные параметры. Расширенная установка: вы сами разбиваете диск и выбираете форматирование и компоненты.', 'التثبيت السهل: يستخدم OS/2-0 القرص الصلب الأول (قسم HPFS موجود أو كل المساحة الحرة) والخيارات الافتراضية. التثبيت المتقدم: تقوم بتقسيم القرص واختيار التهيئة والمكونات.'),
 'No IDE or SATA hard disk was found.': ('Жесткий диск IDE или SATA не найден.', 'لم يتم العثور على قرص صلب IDE أو SATA.'),
 'If the following hardware and country choices are correct, select OK. To change a choice, select the icon next to it.': ('Если указанные ниже оборудование и страна верны, выберите OK. Чтобы изменить параметр, выберите значок рядом с ним.', 'إذا كانت خيارات الأجهزة والبلد التالية صحيحة، فاختر OK. لتغيير خيار، اختر الرمز المجاور له.'),
 'Locale': ('Региональные параметры', 'الإعدادات المحلية'),
 'System': ('Система', 'النظام'),
 'Currently Installed Peripherals': ('Установленные периферийные устройства', 'الأجهزة الطرفية المثبتة حاليا'),
 'Select the partition where OS/2-0 is to be installed. To create an HPFS partition, select a free space, enter its size in MB and select Create.': ('Выберите раздел для установки OS/2-0. Чтобы создать раздел HPFS, выберите свободное место, введите его размер в МБ и выберите Создать.', 'اختر القسم الذي سيثبت عليه OS/2-0. لإنشاء قسم HPFS، اختر مساحة حرة وأدخل حجمها بالميغابايت ثم اختر إنشاء.'),
 'No IDE or SATA hard disk.': ('Нет жесткого диска IDE или SATA.', 'لا يوجد قرص صلب IDE أو SATA.'),
 'Disk ': ('Диск ', 'القرص '),
 'Partition / type / drive / size': ('Раздел / тип / диск / размер', 'القسم / النوع / المحرك / الحجم'),
 'Size (MB):': ('Размер (МБ):', 'الحجم (MB):'),
 'Selected partition: ': ('Выбранный раздел: ', 'القسم المحدد: '),
 'disk ': ('диск ', 'القرص '),
 'File system:': ('Файловая система:', 'نظام الملفات:'),
 'Volume label:': ('Метка тома:', 'تسمية وحدة التخزين:'),
 'Warning: formatting erases all the data on the partition.': ('Внимание: форматирование стирает все данные раздела.', 'تحذير: التهيئة تمحو كل البيانات الموجودة على القسم.'),
 'Select the OS/2-0 components to install on drive ': ('Выберите компоненты OS/2-0 для установки на диск ', 'اختر مكونات OS/2-0 المراد تثبيتها على المحرك '),
 'Space needed: ': ('Требуется места: ', 'المساحة المطلوبة: '),
 'Space available: ': ('Свободно места: ', 'المساحة المتاحة: '),
 'Transferring files to your hard disk.': ('Копирование файлов на жесткий диск.', 'جار نقل الملفات إلى القرص الصلب.'),
 'Please wait...': ('Подождите...', 'يرجى الانتظار...'),
 'Current File:': ('Текущий файл:', 'الملف الحالي:'),
 'The installation failed.': ('Ошибка установки.', 'فشل التثبيت.'),
 'The installation of OS/2-0 is complete.': ('Установка OS/2-0 завершена.', 'اكتمل تثبيت OS/2-0.'),
 ' files copied (': (' файлов скопировано (', ' ملف تم نسخه ('),
 'The hard disk now starts OS/2-0: the % partition will be drive C:.': ('Теперь OS/2-0 запускается с жесткого диска: раздел % станет диском C:.', 'يبدأ OS/2-0 الآن من القرص الصلب: سيصبح القسم % المحرك C:.'),
 'Remove the CD-ROM from the drive, then select Restart. The language (%) and the other settings can be changed later in System Setup.': ('Извлеките компакт-диск из дисковода и выберите Перезагрузить. Язык (%) и другие параметры можно изменить позже в Настройке системы.', 'أخرج القرص المضغوط من المحرك ثم اختر إعادة التشغيل. يمكن تغيير اللغة (%) والإعدادات الأخرى لاحقا في تكوين النظام.'),
 'The partition table is full.': ('Таблица разделов заполнена.', 'جدول الأقسام ممتلئ.'),
 'A partition needs at least 16 MB.': ('Раздел должен быть не менее 16 МБ.', 'يحتاج القسم إلى 16 MB على الأقل.'),
 'Disk write error.': ('Ошибка записи на диск.', 'خطأ في الكتابة على القرص.'),
 'Select a free space first.': ('Сначала выберите свободное место.', 'اختر مساحة حرة أولا.'),
 'Delete partition ': ('Удалить раздел ', 'حذف القسم '),
 'All its data will be lost.': ('Все его данные будут потеряны.', 'ستفقد كل بياناته.'),
 'The start of the disk must be free (2 MB) for the OS/2-0 boot area: delete and create the partitions again.': ('Начало диска (2 МБ) должно быть свободно для загрузочной области OS/2-0: удалите и заново создайте разделы.', 'يجب أن تكون بداية القرص حرة (2 MB) لمنطقة إقلاع OS/2-0: احذف الأقسام وأنشئها من جديد.'),
 'Select an HPFS (07h) partition, or create one in a free space.': ('Выберите раздел HPFS (07h) или создайте его на свободном месте.', 'اختر قسم HPFS (07h)، أو أنشئ قسما في مساحة حرة.'),
 'Formatting failed (error ': ('Форматирование не удалось (ошибка ', 'فشلت التهيئة (الخطأ '),
 'No free space on the first hard disk: use the Advanced Installation.': ('Нет свободного места на первом жестком диске: используйте расширенную установку.', 'لا توجد مساحة حرة على القرص الصلب الأول: استخدم التثبيت المتقدم.'),
 ' not found on the CD-ROM.': (' не найден на компакт-диске.', ' غير موجود على القرص المضغوط.'),
 'The boot area (start of the disk) is too small.': ('Загрузочная область (начало диска) слишком мала.', 'منطقة الإقلاع (بداية القرص) صغيرة جدا.'),
 ' cannot be read.': (' не удается прочитать.', ' تتعذر قراءته.'),
 'Cannot copy ': ('Не удается скопировать ', 'تعذر نسخ '),
 'The disk is full or cannot be written: ': ('Диск заполнен или защищен от записи: ', 'القرص ممتلئ أو لا يمكن الكتابة عليه: '),
 'Cannot write CONFIG.SYS.': ('Не удается записать CONFIG.SYS.', 'تعذرت كتابة CONFIG.SYS.'),
 'Disk boot area': ('Загрузочная область диска', 'منطقة إقلاع القرص'),
 'Select the icon or the title of a choice to see its values; the fields with arrows change with the arrows. The language becomes SET LANGUAGE= in CONFIG.SYS.': ('Выберите значок или название параметра, чтобы увидеть его значения; поля со стрелками меняются стрелками. Язык записывается как SET LANGUAGE= в CONFIG.SYS.', 'اختر رمز الخيار أو عنوانه لرؤية قيمه، وتتغير الحقول ذات الأسهم بالأسهم. تصبح اللغة SET LANGUAGE= في CONFIG.SYS.'),
 'OS/2-0 is installed on an HPFS (07h) primary partition. The first 4 MB of the disk stay free for the boot area (OS2LDR, OS2KRNL, HPFS.IFS).': ('OS/2-0 устанавливается в основной раздел HPFS (07h). Первые 4 МБ диска остаются свободными для загрузочной области (OS2LDR, OS2KRNL, HPFS.IFS).', 'يثبت OS/2-0 على قسم أساسي HPFS (07h). تبقى أول 4 MB من القرص حرة لمنطقة الإقلاع (OS2LDR، OS2KRNL، HPFS.IFS).'),
 'HPFS, the OS/2 file system, is the default. NTFS makes it easier to share files with Windows and Linux; OS/2-0 starts from either. Do not format: reinstall and keep the files.': ('По умолчанию используется HPFS, файловая система OS/2. NTFS упрощает обмен файлами с Windows и Linux; OS/2-0 запускается с обеих. Не форматировать: переустановка с сохранением файлов.', 'HPFS، نظام ملفات OS/2، هو الافتراضي. يسهل NTFS مشاركة الملفات مع Windows و Linux، ويبدأ OS/2-0 من أي منهما. بدون تهيئة: إعادة التثبيت مع الإبقاء على الملفات.'),
 'Use the mouse, or Tab and Enter.': ('Используйте мышь или Tab и Enter.', 'استخدم الفأرة، أو Tab و Enter.'),
 'Exit the installation and restart the computer?': ('Прервать установку и перезагрузить компьютер?', 'هل تريد الخروج من التثبيت وإعادة تشغيل الحاسوب؟'),
 'Format the partition? All its data will be lost.': ('Форматировать раздел? Все его данные будут потеряны.', 'هل تريد تهيئة القسم؟ ستفقد كل بياناته.'),
 'Formatting, please wait...': ('Форматирование, подождите...', 'جار التهيئة، يرجى الانتظار...'),
}

# roumain (page 852) du texte anglais
RO = {
 'Country': 'Țară',
 'Keyboard': 'Tastatură',
 'Language': 'Limbă',
 'Mouse': 'Mouse',
 'Serial Device Support': 'Suport dispozitive seriale',
 'Primary Display': 'Ecran principal',
 'Secondary Display': 'Ecran secundar',
 'Advanced Power Management': 'Gestionare avansată a energiei',
 'PCMCIA Support': 'Suport PCMCIA',
 'CD-ROM Device Support': 'Suport dispozitive CD-ROM',
 'Printer': 'Imprimantă',
 'Multimedia Device Support': 'Suport dispozitive multimedia',
 'SCSI Adapter Support': 'Suport adaptor SCSI',
 'No Support Installed': 'Fără suport instalat',
 'PS/2 (tm) Style Pointing Device': 'Mouse PS/2 (tm)',
 'No Mouse': 'Fără mouse',
 'colors': 'culori',
 'None': 'Niciunul',
 'Support Installed': 'Suport instalat',
 'Other': 'Altul',
 'No printers attached': 'Fără imprimantă',
 'Automatic detection': 'Detectare automată',
 'OS/2-0 Installation': 'Instalare OS/2-0',
 'Back': 'Înapoi',
 'Help': 'Ajutor',
 'Extended': 'Extinsă',
 'Free space': 'Spațiu liber',
 'startable': 'bootabilă',
 'Cancel': 'Anulare',
 'Welcome': 'Bun venit',
 'System Configuration': 'Configurare sistem',
 'Hard Disk Partitioning': 'Partiționarea discului',
 'Formatting': 'Formatare',
 'Select Components': 'Selectare componente',
 'Transferring Files': 'Transfer de fișiere',
 'Installation Complete': 'Instalare terminată',
 'Easy Installation': 'Instalare ușoară',
 'Advanced Installation': 'Instalare avansată',
 'Exit': 'Ieșire',
 'Create': 'Creează',
 'Delete': 'Șterge',
 'Install on this partition': 'Instalează pe această partiție',
 'Next disk': 'Disc următor',
 'HPFS - High Performance File System (recommended)': 'HPFS - High Performance File System (recomandat)',
 'NTFS - shared with Windows and Linux (NTFS.IFS)': 'NTFS - partajat cu Windows și Linux (NTFS.IFS)',
 'FAT32 - readable everywhere: DOS, Windows, Linux (FAT32.IFS)': 'FAT32 - lizibil peste tot: DOS, Windows, Linux (FAT32.IFS)',
 'Do not format: keep the existing files (HPFS, NTFS, FAT32)': 'Fără formatare: păstrează fișierele existente (HPFS, NTFS, FAT32)',
 'Format': 'Formatează',
 'Base system and Presentation Manager': 'Sistemul de bază și Presentation Manager',
 'Desktop (Workplace Shell) and LaunchPad': 'Desktop (Workplace Shell) și LaunchPad',
 'Utilities (ATTRIB, XCOPY, EDLIN...)': 'Utilitare (ATTRIB, XCOPY, EDLIN...)',
 'Library test programs (TEST*.EXE)': 'Programe de test ale bibliotecilor (TEST*.EXE)',
 'Virtual disk in memory (4 MB)': 'Disc virtual în memorie (4 MB)',
 'Games and leisure (Klondike, Chess, Astromancie, Onirologie...)': 'Jocuri și timp liber (Klondike, Șah, Astromancie, Onirologie...)',
 'Multimedia (Digital Audio, MP3 Player, Notator, sound cards)': 'Multimedia (Audio digital, Player MP3, Notator, plăci de sunet)',
 'TCP/IP networking (PRO/1000, PCnet ; Outlink, SMB network drives, PING)': 'Rețea TCP/IP (PRO/1000, PCnet ; Outlink, unități de rețea SMB, PING)',
 'Install': 'Instalează',
 'Restart': 'Repornește',
 'Welcome to OS/2-0': 'Bun venit în OS/2-0',
 'This program installs OS/2-0 on a hard disk of your computer. OS/2-0 will then start from the hard disk, without the CD-ROM.': 'Acest program instalează OS/2-0 pe un disc dur al computerului. OS/2-0 va porni apoi de pe discul dur, fără CD-ROM.',
 'Easy Installation: OS/2-0 uses the first hard disk (existing HPFS partition or all the free space) and the default choices. Advanced Installation: you partition the disk and choose the formatting and the components.': 'Instalare ușoară: OS/2-0 folosește primul disc dur (partiția HPFS existentă sau tot spațiul liber) și opțiunile implicite. Instalare avansată: partiționați discul și alegeți formatarea și componentele.',
 'No IDE or SATA hard disk was found.': 'Nu a fost găsit niciun disc dur IDE sau SATA.',
 'If the following hardware and country choices are correct, select OK. To change a choice, select the icon next to it.': 'Dacă opțiunile de hardware și țară de mai jos sunt corecte, selectați OK. Pentru a modifica o opțiune, selectați pictograma de lângă ea.',
 'Locale': 'Localizare',
 'System': 'Sistem',
 'Currently Installed Peripherals': 'Periferice instalate în prezent',
 'Select the partition where OS/2-0 is to be installed. To create an HPFS partition, select a free space, enter its size in MB and select Create.': 'Selectați partiția în care va fi instalat OS/2-0. Pentru a crea o partiție HPFS, selectați un spațiu liber, introduceți dimensiunea în MB și selectați Creează.',
 'No IDE or SATA hard disk.': 'Niciun disc dur IDE sau SATA.',
 'Disk ': 'Discul ',
 'Partition / type / drive / size': 'Partiție / tip / unitate / dimensiune',
 'Size (MB):': 'Mărime (MB):',
 'Selected partition: ': 'Partiția selectată: ',
 'disk ': 'discul ',
 'File system:': 'Sistem fișiere:',
 'Volume label:': 'Etichetă volum:',
 'Warning: formatting erases all the data on the partition.': 'Atenție: formatarea șterge toate datele de pe partiție.',
 'Select the OS/2-0 components to install on drive ': 'Selectați componentele OS/2-0 de instalat pe unitatea ',
 'Space needed: ': 'Spațiu necesar: ',
 'Space available: ': 'Spațiu disponibil: ',
 'Transferring files to your hard disk.': 'Se transferă fișierele pe discul dur.',
 'Please wait...': 'Așteptați...',
 'Current File:': 'Fișier curent:',
 'The installation failed.': 'Instalarea a eșuat.',
 'The installation of OS/2-0 is complete.': 'Instalarea OS/2-0 s-a încheiat.',
 ' files copied (': ' fișiere copiate (',
 'The hard disk now starts OS/2-0: the % partition will be drive C:.': 'Discul dur pornește acum OS/2-0: partiția % va fi unitatea C:.',
 'Remove the CD-ROM from the drive, then select Restart. The language (%) and the other settings can be changed later in System Setup.': 'Scoateți CD-ROM-ul din unitate, apoi selectați Repornește. Limba (%) și celelalte setări pot fi modificate ulterior în Configurare sistem.',
 'The partition table is full.': 'Tabela de partiții este plină.',
 'A partition needs at least 16 MB.': 'O partiție necesită cel puțin 16 MB.',
 'Disk write error.': 'Eroare scriere disc.',
 'Select a free space first.': 'Selectați mai întâi un spațiu liber.',
 'Delete partition ': 'Ștergeți partiția ',
 'All its data will be lost.': 'Toate datele ei se vor pierde.',
 'The start of the disk must be free (2 MB) for the OS/2-0 boot area: delete and create the partitions again.': 'Începutul discului trebuie să fie liber (2 MB) pentru zona de pornire OS/2-0: ștergeți și creați din nou partițiile.',
 'Select an HPFS (07h) partition, or create one in a free space.': 'Selectați o partiție HPFS (07h) sau creați una într-un spațiu liber.',
 'Formatting failed (error ': 'Formatarea a eșuat (eroare ',
 'No free space on the first hard disk: use the Advanced Installation.': 'Niciun spațiu liber pe primul disc dur: folosiți Instalarea avansată.',
 ' not found on the CD-ROM.': ' nu a fost găsit pe CD-ROM.',
 'The boot area (start of the disk) is too small.': 'Zona de pornire (începutul discului) este prea mică.',
 ' cannot be read.': ' nu poate fi citit.',
 'Cannot copy ': 'Nu se poate copia ',
 'The disk is full or cannot be written: ': 'Discul este plin sau nu poate fi scris: ',
 'Cannot write CONFIG.SYS.': 'Nu se poate scrie CONFIG.SYS.',
 'Disk boot area': 'Zona de pornire disc',
 'Select the icon or the title of a choice to see its values; the fields with arrows change with the arrows. The language becomes SET LANGUAGE= in CONFIG.SYS.': 'Selectați pictograma sau titlul unei opțiuni pentru a vedea valorile ei; câmpurile cu săgeți se schimbă cu săgețile. Limba devine SET LANGUAGE= în CONFIG.SYS.',
 'OS/2-0 is installed on an HPFS (07h) primary partition. The first 4 MB of the disk stay free for the boot area (OS2LDR, OS2KRNL, HPFS.IFS).': 'OS/2-0 se instalează pe o partiție primară HPFS (07h). Primii 4 MB ai discului rămân liberi pentru zona de pornire (OS2LDR, OS2KRNL, HPFS.IFS).',
 'HPFS, the OS/2 file system, is the default. NTFS makes it easier to share files with Windows and Linux; OS/2-0 starts from either. Do not format: reinstall and keep the files.': 'HPFS, sistemul de fișiere OS/2, este implicit. NTFS ușurează partajarea fișierelor cu Windows și Linux; OS/2-0 pornește de pe oricare. Fără formatare: reinstalare cu păstrarea fișierelor.',
 'Use the mouse, or Tab and Enter.': 'Folosiți mouse-ul sau Tab și Enter.',
 'Exit the installation and restart the computer?': 'Ieșiți din instalare și reporniți computerul?',
 'Format the partition? All its data will be lost.': 'Formatați partiția? Toate datele ei se vor pierde.',
 'Formatting, please wait...': 'Formatare, așteptați...',
}

# portugais (PT), suedois (SE) et danois (DK), page 850 : anglais -> (pt, sv, da)
PSD = {
 'Country': ('País', 'Land', 'Land'),
 'Keyboard': ('Teclado', 'Tangentbord', 'Tastatur'),
 'Language': ('Idioma', 'Språk', 'Sprog'),
 'Mouse': ('Rato', 'Mus', 'Mus'),
 'Serial Device Support': ('Suporte de dispositivos série', 'Stöd för serieenheter', 'Serielle enheder'),
 'Primary Display': ('Ecrã principal', 'Primär bildskärm', 'Primær skærm'),
 'Secondary Display': ('Ecrã secundário', 'Sekundär bildskärm', 'Sekundær skærm'),
 'Advanced Power Management': ('Gestão avançada de energia', 'Avancerad energisparfunktion', 'Avanceret strømstyring'),
 'PCMCIA Support': ('Suporte PCMCIA', 'Stöd för PCMCIA', 'Understøttelse af PCMCIA'),
 'CD-ROM Device Support': ('Suporte de unidades CD-ROM', 'Stöd för CD-ROM-enheter', 'Understøttelse af cd-rom-drev'),
 'Printer': ('Impressora', 'Skrivare', 'Printer'),
 'Multimedia Device Support': ('Suporte multimédia', 'Stöd för multimediaenheter', 'Multimedieenheder'),
 'SCSI Adapter Support': ('Suporte de adaptadores SCSI', 'Stöd för SCSI-kort', 'Understøttelse af SCSI-kort'),
 'No Support Installed': ('Sem suporte instalado', 'Inget stöd installerat', 'Ingen understøttelse'),
 'PS/2 (tm) Style Pointing Device': ('Rato PS/2 (tm)', 'Mus av PS/2 (tm)-typ', 'Mus af PS/2 (tm)-typen'),
 'No Mouse': ('Sem rato', 'Ingen mus', 'Ingen mus'),
 'colors': ('cores', 'färger', 'farver'),
 'None': ('Nenhum', 'Ingen', 'Ingen'),
 'Support Installed': ('Suporte instalado', 'Stöd installerat', 'Understøttelse installeret'),
 'Other': ('Outro', 'Annan', 'Anden'),
 'No printers attached': ('Sem impressora', 'Ingen skrivare', 'Ingen printer'),
 'Automatic detection': ('Deteção automática', 'Hitta automatiskt', 'Find automatisk'),
 'OS/2-0 Installation': ('Instalação do OS/2-0', 'Installation av OS/2-0', 'Installation af OS/2-0'),
 'Back': ('Anterior', 'Bakåt', 'Tilbage'),
 'Help': ('Ajuda', 'Hjälp', 'Hjælp'),
 'Extended': ('Estendida', 'Utökad', 'Udvidet'),
 'Free space': ('Espaço livre', 'Ledigt utrymme', 'Ledig plads'),
 'startable': ('arrancável', 'startbar', 'startbar'),
 'Cancel': ('Cancelar', 'Avbryt', 'Annuller'),
 'Welcome': ('Bem-vindo', 'Välkommen', 'Velkommen'),
 'System Configuration': ('Configuração do sistema', 'Systemkonfiguration', 'Systemkonfiguration'),
 'Hard Disk Partitioning': ('Partição do disco rígido', 'Partitionering av hårddisken', 'Partitionering af harddisken'),
 'Formatting': ('Formatação', 'Formatering', 'Formatering'),
 'Select Components': ('Selecionar componentes', 'Välj komponenter', 'Vælg komponenter'),
 'Transferring Files': ('Transferência de ficheiros', 'Överföring av filer', 'Overførsel af filer'),
 'Installation Complete': ('Instalação concluída', 'Installationen är klar', 'Installationen er fuldført'),
 'Easy Installation': ('Instalação fácil', 'Enkel installation', 'Nem installation'),
 'Advanced Installation': ('Instalação avançada', 'Avancerad installation', 'Avanceret installation'),
 'Exit': ('Sair', 'Avsluta', 'Afslut'),
 'Create': ('Criar', 'Skapa', 'Opret'),
 'Delete': ('Eliminar', 'Ta bort', 'Slet'),
 'Install on this partition': ('Instalar nesta partição', 'Installera på denna partition', 'Installer på denne partition'),
 'Next disk': ('Disco seguinte', 'Nästa disk', 'Næste disk'),
 'HPFS - High Performance File System (recommended)': ('HPFS - Sistema de ficheiros de alto desempenho (recomendado)',
   'HPFS - Högpresterande filsystem (rekommenderas)', 'HPFS - Højtydende filsystem (anbefales)'),
 'NTFS - shared with Windows and Linux (NTFS.IFS)': ('NTFS - partilhado com Windows e Linux (NTFS.IFS)',
   'NTFS - delas med Windows och Linux (NTFS.IFS)', 'NTFS - deles med Windows og Linux (NTFS.IFS)'),
 'FAT32 - readable everywhere: DOS, Windows, Linux (FAT32.IFS)': ('FAT32 - legível em todo o lado: DOS, Windows, Linux (FAT32.IFS)',
   'FAT32 - läsbart överallt: DOS, Windows, Linux (FAT32.IFS)', 'FAT32 - kan læses overalt: DOS, Windows, Linux (FAT32.IFS)'),
 'Do not format: keep the existing files (HPFS, NTFS, FAT32)': ('Não formatar: manter os ficheiros existentes (HPFS, NTFS, FAT32)',
   'Formatera inte: behåll befintliga filer (HPFS, NTFS, FAT32)', 'Formater ikke: behold de eksisterende filer (HPFS, NTFS, FAT32)'),
 'Format': ('Formatar', 'Formatera', 'Formater'),
 'Base system and Presentation Manager': ('Sistema base e Presentation Manager', 'Bassystem och Presentation Manager',
   'Basissystem og Presentation Manager'),
 'Desktop (Workplace Shell) and LaunchPad': ('Ambiente de trabalho (Workplace Shell) e LaunchPad',
   'Skrivbord (Workplace Shell) och LaunchPad', 'Skrivebord (Workplace Shell) og LaunchPad'),
 'Utilities (ATTRIB, XCOPY, EDLIN...)': ('Utilitários (ATTRIB, XCOPY, EDLIN...)', 'Verktyg (ATTRIB, XCOPY, EDLIN...)',
   'Hjælpeprogrammer (ATTRIB, XCOPY, EDLIN...)'),
 'Library test programs (TEST*.EXE)': ('Programas de teste das bibliotecas (TEST*.EXE)', 'Testprogram för biblioteken (TEST*.EXE)',
   'Testprogrammer til bibliotekerne (TEST*.EXE)'),
 'Virtual disk in memory (4 MB)': ('Disco virtual em memória (4 MB)', 'Virtuell disk i minnet (4 MB)', 'Virtuel disk i hukommelsen (4 MB)'),
 'Games and leisure (Klondike, Chess, Astromancie, Onirologie...)': ('Jogos e lazer (Klondike, Xadrez, Astromancie, Onirologie...)',
   'Spel och fritid (Klondike, Schack, Astromancie, Onirologie...)', 'Spil og fritid (Klondike, Skak, Astromancie, Onirologie...)'),
 'Multimedia (Digital Audio, MP3 Player, Notator, sound cards)': ('Multimédia (Digital Audio, leitor MP3, Notator, placas de som)',
   'Multimedia (Digital Audio, MP3-spelare, Notator, ljudkort)', 'Multimedier (Digital Audio, MP3-afspiller, Notator, lydkort)'),
 'TCP/IP networking (PRO/1000, PCnet ; Outlink, SMB network drives, PING)': (
   'Rede TCP/IP (PRO/1000, PCnet ; Outlink, unidades de rede SMB, PING)',
   'TCP/IP-nätverk (PRO/1000, PCnet ; Outlink, SMB-nätverksenheter, PING)',
   'TCP/IP-netværk (PRO/1000, PCnet ; Outlink, SMB-netværksdrev, PING)'),
 'Install': ('Instalar', 'Installera', 'Installer'),
 'Restart': ('Reiniciar', 'Starta om', 'Genstart'),
 'Welcome to OS/2-0': ('Bem-vindo ao OS/2-0', 'Välkommen till OS/2-0', 'Velkommen til OS/2-0'),
 'This program installs OS/2-0 on a hard disk of your computer. OS/2-0 will then start from the hard disk, without the CD-ROM.': (
   'Este programa instala o OS/2-0 num disco rígido do seu computador. O OS/2-0 arrancará depois a partir do disco rígido, sem o CD-ROM.',
   'Detta program installerar OS/2-0 på en hårddisk i datorn. OS/2-0 startar sedan från hårddisken, utan cd-skivan.',
   'Dette program installerer OS/2-0 på en harddisk i computeren. OS/2-0 starter derefter fra harddisken, uden cd-rom\'en.'),
 'Easy Installation: OS/2-0 uses the first hard disk (existing HPFS partition or all the free space) and the default choices. Advanced Installation: you partition the disk and choose the formatting and the components.': (
   'Instalação fácil: o OS/2-0 usa o primeiro disco rígido (partição HPFS existente ou todo o espaço livre) e as opções predefinidas. Instalação avançada: particiona o disco e escolhe a formatação e os componentes.',
   'Enkel installation: OS/2-0 använder den första hårddisken (befintlig HPFS-partition eller allt ledigt utrymme) och standardvalen. Avancerad installation: du partitionerar disken och väljer formatering och komponenter.',
   'Nem installation: OS/2-0 bruger den første harddisk (eksisterende HPFS-partition eller al ledig plads) og standardvalgene. Avanceret installation: du partitionerer disken og vælger formatering og komponenter.'),
 'No IDE or SATA hard disk was found.': ('Não foi encontrado nenhum disco rígido IDE ou SATA.', 'Ingen IDE- eller SATA-hårddisk hittades.',
   'Der blev ikke fundet nogen IDE- eller SATA-harddisk.'),
 'If the following hardware and country choices are correct, select OK. To change a choice, select the icon next to it.': (
   'Se as seguintes opções de hardware e de país estiverem corretas, selecione OK. Para alterar uma opção, selecione o ícone ao lado.',
   'Om följande val av maskinvara och land är riktiga väljer du OK. Ändra ett val genom att välja ikonen bredvid det.',
   'Hvis de følgende valg af hardware og land er korrekte, skal du vælge OK. Vælg ikonet ved siden af et valg for at ændre det.'),
 'Locale': ('Região', 'Nationella inställningar', 'Landestandard'),
 'System': ('Sistema', 'System', 'System'),
 'Currently Installed Peripherals': ('Periféricos instalados', 'Installerade enheter', 'Installerede enheder'),
 'Select the partition where OS/2-0 is to be installed. To create an HPFS partition, select a free space, enter its size in MB and select Create.': (
   'Selecione a partição onde o OS/2-0 será instalado. Para criar uma partição HPFS, selecione um espaço livre, indique o tamanho em MB e selecione Criar.',
   'Välj den partition där OS/2-0 ska installeras. Skapa en HPFS-partition genom att välja ett ledigt utrymme, ange storleken i MB och välja Skapa.',
   'Vælg den partition, hvor OS/2-0 skal installeres. Opret en HPFS-partition ved at vælge ledig plads, angive størrelsen i MB og vælge Opret.'),
 'No IDE or SATA hard disk.': ('Nenhum disco rígido IDE ou SATA.', 'Ingen IDE- eller SATA-hårddisk.', 'Ingen IDE- eller SATA-harddisk.'),
 'Disk ': ('Disco ', 'Disk ', 'Disk '),
 'Partition / type / drive / size': ('Partição / tipo / unidade / tamanho', 'Partition / typ / enhet / storlek',
   'Partition / type / drev / størrelse'),
 'Size (MB):': ('Tamanho (MB):', 'Storlek (MB):', 'Størrelse (MB):'),
 'Selected partition: ': ('Partição selecionada: ', 'Vald partition: ', 'Valgt partition: '),
 'disk ': ('disco ', 'disk ', 'disk '),
 'File system:': ('Sistema de ficheiros:', 'Filsystem:', 'Filsystem:'),
 'Volume label:': ('Nome do volume:', 'Volymetikett:', 'Diskenhedsnavn:'),
 'Warning: formatting erases all the data on the partition.': ('Atenção: a formatação apaga todos os dados da partição.',
   'Varning! Formateringen raderar alla data på partitionen.', 'Advarsel: formateringen sletter alle data på partitionen.'),
 'Select the OS/2-0 components to install on drive ': ('Selecione os componentes do OS/2-0 a instalar na unidade ',
   'Välj de OS/2-0-komponenter som ska installeras på enhet ', 'Vælg de OS/2-0-komponenter, der skal installeres på drev '),
 'Space needed: ': ('Espaço necessário: ', 'Utrymme som behövs: ', 'Nødvendig plads: '),
 'Space available: ': ('Espaço disponível: ', 'Tillgängligt utrymme: ', 'Ledig plads: '),
 'Transferring files to your hard disk.': ('A transferir os ficheiros para o disco rígido.', 'Filerna överförs till hårddisken.',
   'Filerne overføres til harddisken.'),
 'Please wait...': ('Aguarde...', 'Vänta...', 'Vent...'),
 'Current File:': ('Ficheiro atual:', 'Aktuell fil:', 'Aktuel fil:'),
 'The installation failed.': ('A instalação falhou.', 'Installationen misslyckades.', 'Installationen mislykkedes.'),
 'The installation of OS/2-0 is complete.': ('A instalação do OS/2-0 está concluída.', 'Installationen av OS/2-0 är klar.',
   'Installationen af OS/2-0 er fuldført.'),
 ' files copied (': (' ficheiros copiados (', ' filer kopierade (', ' filer kopieret ('),
 'The hard disk now starts OS/2-0: the % partition will be drive C:.': (
   'O disco rígido arranca agora o OS/2-0: a partição % será a unidade C:.',
   'Hårddisken startar nu OS/2-0: partitionen % blir enhet C:.',
   'Harddisken starter nu OS/2-0: partitionen % bliver drev C:.'),
 'Remove the CD-ROM from the drive, then select Restart. The language (%) and the other settings can be changed later in System Setup.': (
   'Retire o CD-ROM da unidade e selecione Reiniciar. O idioma (%) e as outras definições podem ser alterados mais tarde na Configuração do sistema.',
   'Ta ut cd-skivan ur enheten och välj Starta om. Språket (%) och de andra inställningarna kan ändras senare i Systeminställningar.',
   'Tag cd-rom\'en ud af drevet, og vælg Genstart. Sproget (%) og de andre indstillinger kan ændres senere i Systemopsætning.'),
 'The partition table is full.': ('A tabela de partições está cheia.', 'Partitionstabellen är full.', 'Partitionstabellen er fuld.'),
 'A partition needs at least 16 MB.': ('Uma partição precisa de pelo menos 16 MB.', 'En partition behöver minst 16 MB.',
   'En partition skal være mindst 16 MB.'),
 'Disk write error.': ('Erro de escrita no disco.', 'Fel vid skrivning till disken.', 'Fejl ved skrivning til disken.'),
 'Select a free space first.': ('Selecione primeiro um espaço livre.', 'Välj först ett ledigt utrymme.', 'Vælg først en ledig plads.'),
 'Delete partition ': ('Eliminar a partição ', 'Ta bort partitionen ', 'Slet partitionen '),
 'All its data will be lost.': ('Todos os seus dados serão perdidos.', 'Alla dess data går förlorade.', 'Alle dens data går tabt.'),
 'The start of the disk must be free (2 MB) for the OS/2-0 boot area: delete and create the partitions again.': (
   'O início do disco tem de estar livre (2 MB) para a área de arranque do OS/2-0: elimine e crie de novo as partições.',
   'Diskens början måste vara ledig (2 MB) för startområdet för OS/2-0: ta bort och skapa partitionerna igen.',
   'Diskens begyndelse skal være ledig (2 MB) til startområdet for OS/2-0: slet partitionerne, og opret dem igen.'),
 'Select an HPFS (07h) partition, or create one in a free space.': (
   'Selecione uma partição HPFS (07h) ou crie uma num espaço livre.',
   'Välj en HPFS-partition (07h) eller skapa en i ett ledigt utrymme.',
   'Vælg en HPFS-partition (07h), eller opret en på ledig plads.'),
 'Formatting failed (error ': ('A formatação falhou (erro ', 'Formateringen misslyckades (fel ', 'Formateringen mislykkedes (fejl '),
 'No free space on the first hard disk: use the Advanced Installation.': (
   'Não há espaço livre no primeiro disco rígido: use a Instalação avançada.',
   'Inget ledigt utrymme på den första hårddisken: använd Avancerad installation.',
   'Ingen ledig plads på den første harddisk: brug Avanceret installation.'),
 ' not found on the CD-ROM.': (' não encontrado no CD-ROM.', ' hittades inte på cd-skivan.', ' blev ikke fundet på cd-rom\'en.'),
 'The boot area (start of the disk) is too small.': ('A área de arranque (início do disco) é demasiado pequena.',
   'Startområdet (diskens början) är för litet.', 'Startområdet (diskens begyndelse) er for lille.'),
 ' cannot be read.': (' não pode ser lido.', ' kan inte läsas.', ' kan ikke læses.'),
 'Cannot copy ': ('Não é possível copiar ', 'Det går inte att kopiera ', 'Kan ikke kopiere '),
 'The disk is full or cannot be written: ': ('O disco está cheio ou não pode ser escrito: ',
   'Disken är full eller kan inte skrivas: ', 'Disken er fuld eller kan ikke skrives: '),
 'Cannot write CONFIG.SYS.': ('Não é possível escrever o CONFIG.SYS.', 'Det går inte att skriva CONFIG.SYS.', 'Kan ikke skrive CONFIG.SYS.'),
 'Disk boot area': ('Área de arranque do disco', 'Diskens startområde', 'Diskens startområde'),
 'Select the icon or the title of a choice to see its values; the fields with arrows change with the arrows. The language becomes SET LANGUAGE= in CONFIG.SYS.': (
   'Selecione o ícone ou o título de uma opção para ver os seus valores; os campos com setas mudam com as setas. O idioma passa a SET LANGUAGE= no CONFIG.SYS.',
   'Välj ikonen eller rubriken för ett val för att se dess värden; fälten med pilar ändras med pilarna. Språket blir SET LANGUAGE= i CONFIG.SYS.',
   'Vælg ikonet eller titlen på et valg for at se dets værdier; felterne med pile ændres med pilene. Sproget bliver til SET LANGUAGE= i CONFIG.SYS.'),
 'OS/2-0 is installed on an HPFS (07h) primary partition. The first 4 MB of the disk stay free for the boot area (OS2LDR, OS2KRNL, HPFS.IFS).': (
   'O OS/2-0 é instalado numa partição primária HPFS (07h). Os primeiros 4 MB do disco ficam livres para a área de arranque (OS2LDR, OS2KRNL, HPFS.IFS).',
   'OS/2-0 installeras på en primär HPFS-partition (07h). De första 4 MB av disken förblir lediga för startområdet (OS2LDR, OS2KRNL, HPFS.IFS).',
   'OS/2-0 installeres på en primær HPFS-partition (07h). De første 4 MB af disken forbliver ledige til startområdet (OS2LDR, OS2KRNL, HPFS.IFS).'),
 'HPFS, the OS/2 file system, is the default. NTFS makes it easier to share files with Windows and Linux; OS/2-0 starts from either. Do not format: reinstall and keep the files.': (
   'O HPFS, o sistema de ficheiros do OS/2, é a opção predefinida. O NTFS facilita a partilha de ficheiros com Windows e Linux; o OS/2-0 arranca de ambos. Não formatar: reinstalar e manter os ficheiros.',
   'HPFS, filsystemet i OS/2, är standard. NTFS gör det lättare att dela filer med Windows och Linux; OS/2-0 startar från båda. Formatera inte: installera om och behåll filerna.',
   'HPFS, filsystemet i OS/2, er standard. NTFS gør det lettere at dele filer med Windows og Linux; OS/2-0 starter fra begge. Formater ikke: geninstaller, og behold filerne.'),
 'Use the mouse, or Tab and Enter.': ('Utilize o rato, ou Tab e Enter.', 'Använd musen eller Tabb och Retur.', 'Brug musen eller Tab og Enter.'),
 'Exit the installation and restart the computer?': ('Sair da instalação e reiniciar o computador?',
   'Avsluta installationen och starta om datorn?', 'Afslut installationen, og genstart computeren?'),
 'Format the partition? All its data will be lost.': ('Formatar a partição? Todos os seus dados serão perdidos.',
   'Formatera partitionen? Alla dess data går förlorade.', 'Formater partitionen? Alle dens data går tabt.'),
 'Formatting, please wait...': ('A formatar, aguarde...', 'Formaterar, vänta...', 'Formaterer, vent...'),
}

CODECS = ('cp932', 'gb2312', 'euc_kr', 'cp866', None, 'cp852', 'cp850', 'cp850', 'cp850')
RO852 = str.maketrans('șțȘȚ', 'şţŞŢ')
cp864 = importlib.machinery.SourceFileLoader(
    'cp864', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'CP864.PY')).load_module()


def enc(txt, cd):
    if cd is None:
        return cp864.visual(txt)
    if cd == 'cp852':
        # roumain : s et t virgule -> s et t cedille (page 852)
        txt = txt.translate(RO852)
    return txt.encode(cd)

def lit(b):
    """octets -> expression Pascal : 'texte'#$82#$A0..., coupee en lignes"""
    parts = []
    cur = ''
    inq = False
    for x in b:
        if 32 <= x < 127 and x != 39:
            if not inq:
                cur += "'"
                inq = True
            cur += chr(x)
        else:
            if inq:
                cur += "'"
                inq = False
            if x == 39:
                cur += '#39'
            else:
                cur += '#$%02X' % x
        if len(cur) > 70 and not inq:
            parts.append(cur)
            cur = ''
    if inq:
        cur += "'"
    if cur:
        parts.append(cur)
    if not parts:
        return "''"
    return ('\n      + ').join(parts)

def pas(s):
    return "'" + s.replace("'", "''") + "'"

out = []
out.append('{ --- debut des textes CJK (TOOLS/MKCJKTX.PY) --- }')
out.append('{ texte japonais (Lg 9, page 932), chinois (10, page 1381), coreen')
out.append('  (11, page 949), russe (12, page 866), arabe (13, page 864, ordre')
out.append('  visuel), roumain (14, page 852), portugais (6), suedois (7) ou')
out.append('  danois (8) (page 850) du texte anglais E ; faux s\'il')
out.append('  n\'y en a pas. Un % de E est')
out.append('  une partie variable, recopiee a la place du % de la traduction.')
out.append('  ECRIT PAR TOOLS/MKCJKTX.PY : modifier les textes dans cet outil. }')
out.append('Function CjkPick(Lg : LongInt; Var R : String; A, B, C, D, E, F, G, H, I : String) : Boolean;')
out.append('Begin')
out.append('  If Lg = 9 Then R := A Else If Lg = 10 Then R := B Else If Lg = 11 Then R := C')
out.append('  Else If Lg = 12 Then R := D Else If Lg = 13 Then R := E Else If Lg = 14 Then R := F')
out.append('  Else If Lg = 6 Then R := G Else If Lg = 7 Then R := H Else R := I;')
out.append('  CjkPick := True;')
out.append('End;')
out.append('')
out.append('Function CjkText(Lg : LongInt; E : String; Var R : String) : Boolean;')
out.append('Var V : String; P : LongInt;')
out.append('Begin')
out.append('  CjkText := False;')
out.append('  V := \'\';')
tmpl = []
for e, j, c, k in T:
    if e not in RA:
        sys.exit('sans traduction russe et arabe : ' + e)
    if e not in RO:
        sys.exit('sans traduction roumaine : ' + e)
    if e not in PSD:
        sys.exit('sans traduction portugaise, suedoise et danoise : ' + e)
    bs = []
    for txt, cd in zip((j, c, k) + RA[e] + (RO[e],) + PSD[e], CODECS):
        b = enc(txt, cd)
        if len(b) > 255:
            sys.exit('trop long (%d octets) : %s' % (len(b), txt))
        bs.append(b)
    if '%' in e:
        tmpl.append((e, bs))
        continue
    out.append('  If E = %s Then' % pas(e))
    out.append('  Begin')
    out.append('    CjkText := CjkPick(Lg, R,')
    out.append('      ' + lit(bs[0]) + ',')
    out.append('      ' + lit(bs[1]) + ',')
    out.append('      ' + lit(bs[2]) + ',')
    out.append('      ' + lit(bs[3]) + ',')
    out.append('      ' + lit(bs[4]) + ',')
    out.append('      ' + lit(bs[5]) + ',')
    out.append('      ' + lit(bs[6]) + ',')
    out.append('      ' + lit(bs[7]) + ',')
    out.append('      ' + lit(bs[8]) + ');')
    out.append('    Exit;')
    out.append('  End;')
for e, bs in tmpl:
    a, b = e.split('%')
    out.append('  If (Length(E) > %d) And (Copy(E, 1, %d) = %s) And (Copy(E, Length(E) - %d, %d) = %s) Then'
               % (len(a) + len(b), len(a), pas(a), len(b) - 1, len(b), pas(b)))
    out.append('  Begin')
    out.append('    V := Copy(E, %d, Length(E) - %d);' % (len(a) + 1, len(a) + len(b)))
    out.append('    CjkText := CjkPick(Lg, R,')
    out.append('      ' + lit(bs[0]) + ',')
    out.append('      ' + lit(bs[1]) + ',')
    out.append('      ' + lit(bs[2]) + ',')
    out.append('      ' + lit(bs[3]) + ',')
    out.append('      ' + lit(bs[4]) + ',')
    out.append('      ' + lit(bs[5]) + ',')
    out.append('      ' + lit(bs[6]) + ',')
    out.append('      ' + lit(bs[7]) + ',')
    out.append('      ' + lit(bs[8]) + ');')
    out.append('    P := Pos(\'%\', R);')
    out.append('    If P > 0 Then R := Copy(R, 1, P - 1) + V + Copy(R, P + 1, 255);')
    out.append('    Exit;')
    out.append('  End;')
out.append('End;')
out.append('{ --- fin des textes CJK --- }')

src = open(SRC, encoding='latin-1').read()
a = src.index('{ --- debut des textes CJK (TOOLS/MKCJKTX.PY) --- }')
b = src.index('{ --- fin des textes CJK --- }') + len('{ --- fin des textes CJK --- }')
src = src[:a] + '\n'.join(out) + src[b:]
open(SRC, 'w', encoding='latin-1', newline='\n').write(src)

# textes anglais de INSTALL.PAS sans traduction
def calls(s):
    for m in re.finditer(r"(?<![A-Za-z0-9_])L\(", s):
        j = m.end(); depth = 1; args = []; cur = ''; q = False
        while depth > 0:
            ch = s[j]
            if q:
                cur += ch
                if ch == "'":
                    if s[j + 1] == "'":
                        cur += "'"; j += 1
                    else:
                        q = False
            else:
                if ch == "'":
                    q = True; cur += ch
                elif ch == '(':
                    depth += 1; cur += ch
                elif ch == ')':
                    depth -= 1
                    if depth == 0:
                        args.append(cur.strip()); break
                    cur += ch
                elif ch == ',' and depth == 1:
                    args.append(cur.strip()); cur = ''
                else:
                    cur += ch
            j += 1
        if len(args) == 6:
            yield args[1]

def ev(e):
    out = ''
    for t in re.findall(r"'(?:[^']|'')*'|#\d+|\+|[^'#+]+", e):
        t = t.strip()
        if not t or t == '+':
            continue
        if t.startswith("'"):
            out += t[1:-1].replace("''", "'")
        elif t.startswith('#'):
            out += chr(int(t[1:]))
        else:
            out += '%'
    return out

have = set(x[0] for x in T)
miss = sorted(set(ev(e) for e in calls(src)) - have - {'%'})
for m in miss:
    print('sans traduction :', m)
print(len(T), 'textes ecrits dans INSTALL.PAS')
