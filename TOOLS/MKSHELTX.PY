#!/usr/bin/env python3
# @author: Sylvain Maltais (support@gladir.com)
# @created: 2026
# @website(https://www.gladir.com/os2-0)
# @description: MKSHELTX - outil hote : ecrit dans PMSHELL.PAS les
#   traductions des textes du bureau (Workplace Shell) en quatorze langues.
#
# Usage : python3 TOOLS/MKSHELTX.PY [<racine du depot>]
#
# Les textes du bureau sont ecrits en francais dans PMSHELL.PAS ; la
# fonction Tr les traduit au moment de les afficher (voir PMSHELL.PAS,
# partie "Langue du bureau"). Cet outil ecrit, entre les lignes
#   { --- debut des traductions du bureau (TOOLS/MKSHELTX.PY) --- }
#   { --- fin des traductions du bureau --- }
# les fonctions TrIdx (numero d'un texte francais, par un hachage) et
# TrGet (traduction du texte K dans la langue Lg). Les textes sont donnes
# ici en UTF-8 et ecrits dans le source Pascal en octets de la page de
# codes de chaque langue (#$xx) : le source reste en ASCII et la
# construction n'a pas besoin de Python.
#   1 anglais, 2 allemand, 3 espagnol, 4 italien, 5 albanais, 6 portugais,
#   7 suedois, 8 danois : page 850
#   9 japonais : 932 (Shift-JIS), 10 chinois : 1381 (GB 2312),
#   11 coreen : 949 (KS X 1001), 12 russe : 866
#   13 arabe : 864, formes de presentation en ordre visuel (TOOLS/CP864.PY)
#   14 roumain : 852 (s et t virgule ecrits s et t cedille, seuls presents
#   dans la page 852)
#
# L'outil signale les textes des appels d'affichage de PMSHELL.PAS
# (NewItem, MenuAdd, NbText, ShowMsg...) qui n'ont pas de traduction (ils
# restent en francais) et refuse une chaine de plus de 255 octets.
#
# Les trente-quatre autres langues (bengali a vietnamien, numeros 15 a 46 ;
# irlandais 47 et maltais 48, demande 162)
# ont leurs textes dans TOOLS/TRAD/*.TXT, ecrits dans PMSHELL.PAS et
# LAUNCHPAD.PAS par TOOLS/MKLANGS.PY (fonction NtText) ; cette table-ci
# sert de reference (texte francais -> cle) pour MKLANGS.
import os, re, sys, importlib.machinery

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, '..')
SRC = os.path.join(ROOT, 'PMSHELL.PAS')
cp864 = importlib.machinery.SourceFileLoader('cp864', os.path.join(HERE, 'CP864.PY')).load_module()

LANGS = ('en', 'de', 'es', 'it', 'sq', 'pt', 'sv', 'da', 'ja', 'zh', 'ko', 'ru', 'ar', 'ro')
CODECS = ('cp850',) * 8 + ('cp932', 'gb2312', 'euc_kr', 'cp866', None, 'cp852')

# francais, puis les quatorze langues dans l'ordre de LANGS
# --- debut de la table ---
T = [ ('(CMD.EXE et les commandes).', '(CMD.EXE and the commands).', '(CMD.EXE und die Befehle).', '(CMD.EXE y los comandos).', '(CMD.EXE e i comandi).', '(CMD.EXE dhe komandat).', '(CMD.EXE e os comandos).', '(CMD.EXE och kommandona).', '(CMD.EXE og kommandoerne).', '(CMD.EXE とコマンド)。', '(CMD.EXE 和各命令)。', '(CMD.EXE 및 명령).', '(CMD.EXE и команды).', '(CMD.EXE والأوامر).', '(CMD.EXE și comenzile).'),
 ('(VirtualBox : Ctrl droit+Suppr)', '(VirtualBox: Right Ctrl+Del)', '(VirtualBox: Strg rechts+Entf)', '(VirtualBox: Ctrl derecho+Supr)', '(VirtualBox: Ctrl destro+Canc)', '(VirtualBox: Ctrl djathtas+Del)', '(VirtualBox: Ctrl direito+Del)', '(VirtualBox: höger Ctrl+Delete)', '(VirtualBox: højre Ctrl+Delete)', '(VirtualBox: 右Ctrl+Del)', '(VirtualBox: 右 Ctrl+Del)', '(VirtualBox: 오른쪽 Ctrl+Del)', '(VirtualBox: правый Ctrl+Del)', '(VirtualBox: Ctrl الأيمن+Del)', '(VirtualBox: Ctrl dreapta+Del)'),
 ('12 heures', '12 hours', '12 Stunden', '12 horas', '12 ore', '12 orë', '12 horas', '12 timmar', '12 timer', '12 時間制', '12 小时制', '12시간제', '12 часов', '12 ساعة', '12 ore'),
 ('24 heures', '24 hours', '24 Stunden', '24 horas', '24 ore', '24 orë', '24 horas', '24 timmar', '24 timer', '24 時間制', '24 小时制', '24시간제', '24 часа', '24 ساعة', '24 de ore'),
 ('3 secondes', '3 seconds', '3 Sekunden', '3 segundos', '3 secondi', '3 sekonda', '3 segundos', '3 sekunder', '3 sekunder', '3 秒', '3 秒', '3초', '3 секунды', '3 ثوان', '3 secunde'),
 ('5 secondes', '5 seconds', '5 Sekunden', '5 segundos', '5 secondi', '5 sekonda', '5 segundos', '5 sekunder', '5 sekunder', '5 秒', '5 秒', '5초', '5 секунд', '5 ثوان', '5 secunde'),
 ('Accès', 'Accès', 'Accès', 'Accès', 'Accès', 'Accès', 'Accès', 'Accès', 'Accès', 'Acces', 'Acces', 'Acces', 'Acces', 'Acces', 'Acces'),
 ('Acrodoc', 'Acrodoc', 'Acrodoc', 'Acrodoc', 'Acrodoc', 'Acrodoc', 'Acrodoc', 'Acrodoc', 'Acrodoc', 'Acrodoc', 'Acrodoc', 'Acrodoc', 'Acrodoc', 'Acrodoc', 'Acrodoc'),
 ('Ada Developer', 'Ada Developer', 'Ada Developer', 'Ada Developer', 'Ada Developer', 'Ada Developer', 'Ada Developer', 'Ada Developer', 'Ada Developer', 'Ada Developer', 'Ada Developer', 'Ada Developer', 'Ada Developer', 'Ada Developer', 'Ada Developer'),
 ('Affectations', 'Mappings', 'Belegung', 'Asignación', 'Assegnazioni', 'Caktimet', 'Atribuições', 'Tilldelning', 'Tildeling', '割り当て', '按钮分配', '할당', 'Назначения', 'التعيينات', 'Asocieri'),
 ('Agent conversationnel', 'Chat Agent', 'Chat-Agent', 'Agente conversacional', 'Agente conversazionale', 'Agjent bisede', 'Agente conversacional', 'Samtalsagent', 'Samtaleagent', '対話エージェント', '对话代理', '대화 에이전트', 'Диалоговый агент', 'وكيل المحادثة', 'Agent de chat'),
 ('Aide', 'Help', 'Hilfe', 'Ayuda', 'Aiuto', 'Ndihmë', 'Ajuda', 'Hjälp', 'Hjælp', 'ヘルプ', '帮助', '도움말', 'Справка', 'تعليمات', 'Ajutor'),
 ('Aide - Pays', 'Help - Country', 'Hilfe - Land', 'Ayuda - País', 'Aiuto - Paese', 'Ndihmë - Vendi', 'Ajuda - País', 'Hjälp - Land', 'Hjælp - Land', 'ヘルプ - 国', '帮助 - 国家', '도움말 - 국가', 'Справка - Страна', 'تعليمات - البلد', 'Ajutor - Țară'),
 ('Aide - Souris', 'Help - Mouse', 'Hilfe - Maus', 'Ayuda - Ratón', 'Aiuto - Mouse', 'Ndihmë - Miu', 'Ajuda - Rato', 'Hjälp - Mus', 'Hjælp - Mus', 'ヘルプ - マウス', '帮助 - 鼠标', '도움말 - 마우스', 'Справка - Мышь', 'تعليمات - الفأرة', 'Ajutor - Mouse'),
 ('Aide du bureau', 'Desktop Help', 'Desktop-Hilfe', 'Ayuda del escritorio', 'Aiuto della scrivania', 'Ndihmë për desktopin', 'Ajuda do ambiente', 'Skrivbordshjälp', 'Skrivebordshjælp', 'デスクトップのヘルプ', '桌面帮助', '바탕 화면 도움말', 'Справка по рабочему столу', 'تعليمات سطح المكتب', 'Ajutor desktop'),
 ('Ai~de', '~Help', '~Hilfe', 'A~yuda', 'A~iuto', '~Ndihmë', '~Ajuda', '~Hjälp', '~Hjælp', 'ヘルプ(~H)', '帮助(~H)', '도움말(~H)', '~Справка', 'تعليمات(~H)', '~Ajutor'),
 ('Albanie', 'Albania', 'Albanien', 'Albania', 'Albania', 'Shqipëria', 'Albânia', 'Albanien', 'Albanien', 'アルバニア', '阿尔巴尼亚', '알바니아', 'Албания', 'ألبانيا', 'Albania'),
 ('Allemagne', 'Germany', 'Deutschland', 'Alemania', 'Germania', 'Gjermania', 'Alemanha', 'Tyskland', 'Tyskland', 'ドイツ', '德国', '독일', 'Германия', 'ألمانيا', 'Germania'),
 ('Alunissage', 'Lunar Landing', 'Mondlandung', 'Alunizaje', 'Allunaggio', 'Zbritja në Hënë', 'Alunagem', 'Månlandning', 'Månelanding', '月面着陸', '登月', '달 착륙', 'Посадка на Луну', 'الهبوط على القمر', 'Aselenizare'),
 ('Amérique latine', 'Latin America', 'Lateinamerika', 'América Latina', 'America Latina', 'Amerika Latine', 'América Latina', 'Latinamerika', 'Latinamerika', 'ラテンアメリカ', '拉丁美洲', '라틴 아메리카', 'Латинская Америка', 'أمريكا اللاتينية', 'America Latină'),
 ('Anagramme', 'Anagram', 'Anagramm', 'Anagrama', 'Anagramma', 'Anagram', 'Anagrama', 'Anagram', 'Anagram', 'アナグラム', '字母重组', '애너그램', 'Анаграмма', 'الجناس التصحيفي', 'Anagramă'),
 ('Anatomie 3D du système circulatoire', '3D Anatomy of the Circulatory System', '3D-Anatomie des Kreislaufsystems', 'Anatomía 3D del sistema circulatorio', 'Anatomia 3D del sistema circolatorio', 'Anatomia 3D e sistemit të qarkullimit', 'Anatomia 3D do sistema circulatório', '3D-anatomi av blodomloppet', '3D-anatomi af kredsløbet', '循環器系の3D解剖図', '循环系统三维解剖', '순환계 3D 해부학', '3D-анатомия кровеносной системы', 'تشريح 3D للجهاز الدوري', 'Anatomia 3D a sistemului circulator'),
 ('Anglo-saxonnes', 'Imperial', 'Angloamerikanisch', 'Anglosajonas', 'Anglosassoni', 'Anglo-saksone', 'Anglo-saxónicas', 'Anglosaxiska', 'Angelsaksiske', 'ヤード・ポンド法', '英制', '야드파운드법', 'Английские', 'الإنجليزية', 'Imperiale'),
 ('Année, mois, jour (AAAA/MM/JJ)', 'Year, month, day (YYYY/MM/DD)', 'Jahr, Monat, Tag (JJJJ/MM/TT)', 'Año, mes, día (AAAA/MM/DD)', 'Anno, mese, giorno (AAAA/MM/GG)', 'Viti, muaji, dita (VVVV/MM/DD)', 'Ano, mês, dia (AAAA/MM/DD)', 'År, månad, dag (ÅÅÅÅ/MM/DD)', 'År, måned, dag (ÅÅÅÅ/MM/DD)', '年、月、日 (YYYY/MM/DD)', '年、月、日 (YYYY/MM/DD)', '연, 월, 일 (YYYY/MM/DD)', 'Год, месяц, день (ГГГГ/ММ/ДД)', 'سنة، شهر، يوم (YYYY/MM/DD)', 'An, lună, zi (AAAA/LL/ZZ)'),
 ('Annuler', 'Cancel', 'Abbrechen', 'Cancelar', 'Annulla', 'Anulo', 'Cancelar', 'Avbryt', 'Annuller', 'キャンセル', '取消', '취소', 'Отмена', 'إلغاء', 'Anulare'),
 ('Aperçu :', 'Preview:', 'Vorschau:', 'Vista previa:', 'Anteprima:', 'Pamja paraprake:', 'Pré-visualização:', 'Förhandsvisning:', 'Eksempel:', 'プレビュー:', '预览:', '미리 보기:', 'Образец:', 'معاينة:', 'Exemplu:'),
 ('Appliquer', 'Apply', 'Anwenden', 'Aplicar', 'Applica', 'Zbato', 'Aplicar', 'Verkställ', 'Anvend', '適用', '应用', '적용', 'Применить', 'تطبيق', 'Aplică'),
 ('Appuyez sur Ctrl+Alt+Suppr pour le', 'Press Ctrl+Alt+Del to', 'Drücken Sie Strg+Alt+Entf, um ihn', 'Pulse Ctrl+Alt+Supr para', 'Premere Ctrl+Alt+Canc per', 'Shtypni Ctrl+Alt+Del për ta', 'Prima Ctrl+Alt+Del para o', 'Tryck på Ctrl+Alt+Delete för att', 'Tryk på Ctrl+Alt+Delete for at', 'ロックを解除するには Ctrl+Alt+Del を', '按 Ctrl+Alt+Del 可将其', '잠금을 해제하려면 Ctrl+Alt+Del을', 'Нажмите Ctrl+Alt+Del, чтобы', 'اضغط Ctrl+Alt+Del لإلغاء', 'Apăsați Ctrl+Alt+Del ca să-l'),
 ('Après-midi (PM) :', 'Afternoon (PM):', 'Nachmittag (PM):', 'Tarde (PM):', 'Pomeriggio (PM):', 'Pasdite (PM):', 'Tarde (PM):', 'Eftermiddag (PM):', 'Eftermiddag (PM):', '午後 (PM):', '下午 (PM):', '오후(PM):', 'После полудня (PM):', 'بعد الظهر (PM):', 'După-amiază (PM):'),
 ('Architecture', 'Architecture', 'Architektur', 'Arquitectura', 'Architettura', 'Arkitektura', 'Arquitetura', 'Arkitektur', 'Arkitektur', 'アーキテクチャ', '体系结构', '아키텍처', 'Архитектура', 'البنية', 'Arhitectură'),
 ('Archive compressé', 'Compressed Archive', 'Komprimiertes Archiv', 'Archivo comprimido', 'Archivio compresso', 'Arkiv i ngjeshur', 'Arquivo comprimido', 'Komprimerat arkiv', 'Komprimeret arkiv', '圧縮アーカイブ', '压缩档案', '압축 파일', 'Сжатый архив', 'أرشيف مضغوط', 'Arhivă comprimată'),
 ('Argent', 'Silver', 'Silber', 'Plata', 'Argento', 'Argjend', 'Prata', 'Silver', 'Sølv', '銀', '银牌', '은', 'Серебро', 'فضة', 'Argint'),
 ('Arrêt', 'Shut down', 'Herunterfahren', 'Apagar', 'Arresto', 'Fikja', 'Encerrar', 'Stäng av', 'Luk ned', 'シャットダウン', '关机', '시스템 종료', 'Завершение работы', 'إيقاف التشغيل', 'Oprire'),
 ('Arrêter...', 'Shut down...', 'Herunterfahren...', 'Apagar...', 'Arresta...', 'Fik...', 'Encerrar...', 'Stäng av...', 'Luk ned...', 'シャットダウン...', '关机...', '시스템 종료...', 'Завершить работу...', 'إيقاف التشغيل...', 'Oprire...'),
 ('Assembler Developer', 'Assembler Developer', 'Assembler Developer', 'Assembler Developer', 'Assembler Developer', 'Assembler Developer', 'Assembler Developer', 'Assembler Developer', 'Assembler Developer', 'Assembler Developer', 'Assembler Developer', 'Assembler Developer', 'Assembler Developer', 'Assembler Developer', 'Assembler Developer'),
 ('Astromancie', 'Astromancy', 'Astromantie', 'Astromancia', 'Astromanzia', 'Astromanci', 'Astromancia', 'Astromanti', 'Astromanti', '占星術', '占星术', '점성술', 'Астромантия', 'التنجيم', 'Astromanție'),
 ('Astronomie', 'Astronomy', 'Astronomie', 'Astronomía', 'Astronomia', 'Astronomia', 'Astronomia', 'Astronomi', 'Astronomi', '天文学', '天文学', '천문학', 'Астрономия', 'علم الفلك', 'Astronomie'),
 ('Audio numérique', 'Digital Audio', 'Digitales Audio', 'Audio digital', 'Audio digitale', 'Audio dixhitale', 'Áudio digital', 'Digitalt ljud', 'Digital lyd', 'デジタルオーディオ', '数字音频', '디지털 오디오', 'Цифровое аудио', 'الصوت الرقمي', 'Audio digital'),
 ('Australie', 'Australia', 'Australien', 'Australia', 'Australia', 'Australia', 'Austrália', 'Australien', 'Australien', 'オーストラリア', '澳大利亚', '오스트레일리아', 'Австралия', 'أستراليا', 'Australia'),
 ('Avant-midi (AM) :', 'Morning (AM):', 'Vormittag (AM):', 'Mañana (AM):', 'Mattino (AM):', 'Paradite (AM):', 'Manhã (AM):', 'Förmiddag (AM):', 'Formiddag (AM):', '午前 (AM):', '上午 (AM):', '오전(AM):', 'До полудня (AM):', 'قبل الظهر (AM):', 'Dimineață (AM):'),
 ('Aviation de 1942', '1942 Aviation', 'Luftfahrt 1942', 'Aviación de 1942', 'Aviazione del 1942', 'Aviacioni i 1942', 'Aviação de 1942', 'Luftstrid 1942', 'Luftkamp 1942', '1942年の航空戦', '1942 空战', '1942 항공전', 'Авиация 1942', 'طيران 1942', 'Aviația din 1942'),
 ('A~rrêt...', 'Shut ~down...', 'Herunter~fahren...', 'Apa~gar...', 'Arres~to...', '~Fik...', '~Encerrar...', '~Stäng av...', '~Luk ned...', 'シャットダウン(~U)...', '关机(~U)...', '시스템 종료(~U)...', '~Завершение работы...', 'إيقاف التشغيل(~D)...', '~Oprire...'),
 ('Baby', 'Baby', 'Baby', 'Bebé', 'Bebè', 'Baby', 'Baby', 'Baby', 'Baby', 'ベビー', '救宝宝', '베이비', 'Малыши', 'الرضع', 'Baby'),
 ('Baccarat', 'Baccarat', 'Baccara', 'Bacará', 'Baccarà', 'Bakara', 'Baccarat', 'Baccarat', 'Baccarat', 'バカラ', '百家乐', '바카라', 'Баккара', 'باكارا', 'Baccarat'),
 ('Backgammon', 'Backgammon', 'Backgammon', 'Backgammon', 'Backgammon', 'Tavëll', 'Gamão', 'Backgammon', 'Backgammon', 'バックギャモン', '双陆棋', '백개먼', 'Нарды', 'طاولة الزهر', 'Backgammon'),
 ('Badugi', 'Badugi', 'Badugi', 'Badugi', 'Badugi', 'Badugi', 'Badugi', 'Badugi', 'Badugi', 'バドゥギ', 'Badugi', '바둑이', 'Бадуги', 'بادوجي', 'Badugi'),
 ('Barbu', 'Barbu', 'Barbu', 'Barbu', 'Barbu', 'Barbu', 'Barbu', 'Barbu', 'Barbu', 'Barbu', 'Barbu', 'Barbu', 'Барбю', 'باربو', 'Barbu'),
 ('Baseball', 'Baseball', 'Baseball', 'Béisbol', 'Baseball', 'Bejsboll', 'Basebol', 'Baseboll', 'Baseball', '野球', '棒球', '야구', 'Бейсбол', 'البيسبول', 'Baseball'),
 ('DOS à partir de A:', 'DOS from A:', 'DOS von A:', 'DOS desde A:', 'DOS da A:', 'DOS nga A:', 'DOS a partir de A:', 'DOS från A:', 'DOS fra A:', 'A: から DOS', '从 A: 启动 DOS', 'A:에서 DOS', 'DOS с диска A:', 'DOS من A:', 'DOS de pe A:'),
 ('Atari ST plein écran', 'Atari ST Full Screen', 'Atari ST-Vollbild', 'Atari ST pantalla completa', 'Atari ST a schermo intero', 'Atari ST në ekran të plotë', 'Atari ST em ecrã inteiro', 'Atari ST i helskärm', 'Atari ST i fuld skærm', 'Atari ST 全画面', 'Atari ST 全屏', 'Atari ST 전체 화면', 'Atari ST на весь экран', 'Atari ST ملء الشاشة', 'Atari ST pe tot ecranul'),
 ('Fenêtre Atari ST', 'Atari ST Window', 'Atari ST-Fenster', 'Ventana Atari ST', 'Finestra Atari ST', 'Dritare Atari ST', 'Janela Atari ST', 'Atari ST-fönster', 'Atari ST-vindue', 'Atari ST ウィンドウ', 'Atari ST 窗口', 'Atari ST 창', 'Окно Atari ST', 'نافذة Atari ST', 'Fereastră Atari ST'),
 ('Fenêtre Amiga', 'Amiga Window', 'Amiga-Fenster', 'Ventana Amiga', 'Finestra Amiga', 'Dritare Amiga', 'Janela Amiga', 'Amiga-fönster', 'Amiga-vindue', 'Amiga ウィンドウ', 'Amiga 窗口', 'Amiga 창', 'Окно Amiga', 'نافذة Amiga', 'Fereastră Amiga'),
 ('Amiga plein écran', 'Amiga Full Screen', 'Amiga-Vollbild', 'Amiga pantalla completa', 'Amiga a schermo intero', 'Amiga në ekran të plotë', 'Amiga em ecrã inteiro', 'Amiga i helskärm', 'Amiga i fuld skærm', 'Amiga 全画面', 'Amiga 全屏', 'Amiga 전체 화면', 'Amiga на весь экран', 'Amiga ملء الشاشة', 'Amiga pe tot ecranul'),
 ('OS-9 Level I en fenêtre', 'OS-9 Level I Window', 'OS-9 Level I im Fenster', 'OS-9 Level I en ventana', 'OS-9 Level I in finestra', 'OS-9 Level I në dritare', 'OS-9 Level I em janela', 'OS-9 Level I i fönster', 'OS-9 Level I i vindue', 'OS-9 Level I (ウィンドウ)', 'OS-9 Level I 窗口', 'OS-9 Level I 창', 'OS-9 Level I в окне', 'OS-9 Level I في نافذة', 'OS-9 Level I în fereastră'),
 ('OS-9 Level I plein écran', 'OS-9 Level I Full Screen', 'OS-9 Level I-Vollbild', 'OS-9 Level I pantalla completa', 'OS-9 Level I a schermo intero', 'OS-9 Level I në ekran të plotë', 'OS-9 Level I em ecrã inteiro', 'OS-9 Level I i helskärm', 'OS-9 Level I i fuld skærm', 'OS-9 Level I 全画面', 'OS-9 Level I 全屏', 'OS-9 Level I 전체 화면', 'OS-9 Level I на весь экран', 'OS-9 Level I ملء الشاشة', 'OS-9 Level I pe tot ecranul'),
 ('OS-9 Level II en fenêtre', 'OS-9 Level II Window', 'OS-9 Level II im Fenster', 'OS-9 Level II en ventana', 'OS-9 Level II in finestra', 'OS-9 Level II në dritare', 'OS-9 Level II em janela', 'OS-9 Level II i fönster', 'OS-9 Level II i vindue', 'OS-9 Level II (ウィンドウ)', 'OS-9 Level II 窗口', 'OS-9 Level II 창', 'OS-9 Level II в окне', 'OS-9 Level II في نافذة', 'OS-9 Level II în fereastră'),
 ('OS-9 Level II plein écran', 'OS-9 Level II Full Screen', 'OS-9 Level II-Vollbild', 'OS-9 Level II pantalla completa', 'OS-9 Level II a schermo intero', 'OS-9 Level II në ekran të plotë', 'OS-9 Level II em ecrã inteiro', 'OS-9 Level II i helskärm', 'OS-9 Level II i fuld skærm', 'OS-9 Level II 全画面', 'OS-9 Level II 全屏', 'OS-9 Level II 전체 화면', 'OS-9 Level II на весь экран', 'OS-9 Level II ملء الشاشة', 'OS-9 Level II pe tot ecranul'),
 ('Bash en fenêtre', 'Bash Window', 'Bash im Fenster', 'Bash en ventana', 'Bash in finestra', 'Bash në dritare', 'Bash em janela', 'Bash i fönster', 'Bash i vindue', 'Bash (ウィンドウ)', 'Bash 窗口', 'Bash 창', 'Bash в окне', 'Bash في نافذة', 'Fereastră Bash'),
 ('Bash plein écran', 'Bash Full Screen', 'Bash-Vollbild', 'Bash pantalla completa', 'Bash a schermo intero', 'Bash në ekran të plotë', 'Bash em ecrã inteiro', 'Bash i helskärm', 'Bash i fuld skærm', 'Bash (全画面)', 'Bash 全屏', 'Bash 전체 화면', 'Bash на весь экран', 'Bash ملء الشاشة', 'Bash pe tot ecranul'),
 ('WIN-OS/2 en fenêtre', 'WIN-OS/2 Window', 'WIN-OS/2 im Fenster', 'WIN-OS/2 en ventana', 'WIN-OS/2 in finestra', 'WIN-OS/2 në dritare', 'WIN-OS/2 em janela', 'WIN-OS/2 i fönster', 'WIN-OS/2 i vindue', 'WIN-OS/2 (ウィンドウ)', 'WIN-OS/2 窗口', 'WIN-OS/2 창', 'WIN-OS/2 в окне', 'WIN-OS/2 في نافذة', 'Fereastră WIN-OS/2'),
 ('WIN-OS/2 plein écran', 'WIN-OS/2 Full Screen', 'WIN-OS/2-Vollbild', 'WIN-OS/2 pantalla completa', 'WIN-OS/2 a schermo intero', 'WIN-OS/2 në ekran të plotë', 'WIN-OS/2 em ecrã inteiro', 'WIN-OS/2 i helskärm', 'WIN-OS/2 i fuld skærm', 'WIN-OS/2 (全画面)', 'WIN-OS/2 全屏', 'WIN-OS/2 전체 화면', 'WIN-OS/2 на весь экран', 'WIN-OS/2 ملء الشاشة', 'WIN-OS/2 pe tot ecranul'),
 ('Zero PowerSheller en fenêtre', 'Zero PowerSheller Window', 'Zero PowerSheller im Fenster', 'Zero PowerSheller en ventana', 'Zero PowerSheller in finestra', 'Zero PowerSheller në dritare', 'Zero PowerSheller em janela', 'Zero PowerSheller i fönster', 'Zero PowerSheller i vindue', 'Zero PowerSheller (ウィンドウ)', 'Zero PowerSheller 窗口', 'Zero PowerSheller 창', 'Zero PowerSheller в окне', 'Zero PowerSheller في نافذة', 'Fereastră Zero PowerSheller'),
 ('Zero PowerSheller plein écran', 'Zero PowerSheller Full Screen', 'Zero PowerSheller-Vollbild', 'Zero PowerSheller pantalla completa', 'Zero PowerSheller a schermo intero', 'Zero PowerSheller në ekran të plotë', 'Zero PowerSheller em ecrã inteiro', 'Zero PowerSheller i helskärm', 'Zero PowerSheller i fuld skærm', 'Zero PowerSheller (全画面)', 'Zero PowerSheller 全屏', 'Zero PowerSheller 전체 화면', 'Zero PowerSheller на весь экран', 'Zero PowerSheller ملء الشاشة', 'Zero PowerSheller pe tot ecranul'),
 ('Bataille', 'War', 'Krieg', 'Guerra', 'Battaglia', 'Beteja', 'Batalha', 'Krig', 'Krig', '戦争 (トランプ)', '比大小', '전쟁 (카드)', 'Пьяница', 'الحرب', 'Război'),
 ('Bataille de chars', 'Tank Battle', 'Panzerschlacht', 'Batalla de tanques', 'Battaglia di carri', 'Beteja e tankeve', 'Batalha de tanques', 'Stridsvagnsstrid', 'Kampvognskamp', '戦車戦', '坦克大战', '탱크 전투', 'Танковый бой', 'معركة الدبابات', 'Luptă de tancuri'),
 ('Bataille navale', 'Battleship', 'Schiffe versenken', 'Hundir la flota', 'Battaglia navale', 'Beteja detare', 'Batalha naval', 'Sänka skepp', 'Sænke slagskibe', '海戦ゲーム', '海战棋', '해전 게임', 'Морской бой', 'معركة بحرية', 'Vaporașe'),
 ('Belgique', 'Belgium', 'Belgien', 'Bélgica', 'Belgio', 'Belgjika', 'Bélgica', 'Belgien', 'Belgien', 'ベルギー', '比利时', '벨기에', 'Бельгия', 'بلجيكا', 'Belgia'),
 ('Billard', 'Billiards', 'Billard', 'Billar', 'Biliardo', 'Bilardo', 'Bilhar', 'Biljard', 'Billard', 'ビリヤード', '台球', '당구', 'Бильярд', 'البلياردو', 'Biliard'),
 ('Bingo', 'Bingo', 'Bingo', 'Bingo', 'Bingo', 'Bingo', 'Bingo', 'Bingo', 'Bingo', 'ビンゴ', '宾果', '빙고', 'Бинго', 'بينغو', 'Bingo'),
 ('BlackJack', 'BlackJack', 'BlackJack', 'BlackJack', 'BlackJack', 'BlackJack', 'BlackJack', 'BlackJack', 'BlackJack', 'ブラックジャック', '二十一点', '블랙잭', 'Блэкджек', 'بلاك جاك', 'BlackJack'),
 ('Blanc', 'White', 'Weiß', 'Blanco', 'Bianco', 'E bardhë', 'Branco', 'Vit', 'Hvid', '白', '白色', '흰색', 'Белый', 'أبيض', 'Alb'),
 ('Bleu', 'Blue', 'Blau', 'Azul', 'Blu', 'Blu', 'Azul', 'Blå', 'Blå', '青', '蓝色', '파랑', 'Синий', 'أزرق', 'Albastru'),
 ('Bleu foncé', 'Dark Blue', 'Dunkelblau', 'Azul oscuro', 'Blu scuro', 'Blu e errët', 'Azul escuro', 'Mörkblå', 'Mørkeblå', '濃い青', '深蓝色', '진한 파랑', 'Темно-синий', 'أزرق داكن', 'Bleumarin'),
 ('Bloc-notes', 'Notepad', 'Editor', 'Bloc de notas', 'Blocco note', 'Bllok shënimesh', 'Bloco de notas', 'Anteckningar', 'Notesblok', 'メモ帳', '记事本', '메모장', 'Блокнот', 'المفكرة', 'Notepad'),
 ('Blox', 'Blox', 'Blox', 'Blox', 'Blox', 'Blox', 'Blox', 'Blox', 'Blox', 'Blox', 'Blox', 'Blox', 'Blox', 'Blox', 'Blox'),
 ('Bonhomme pendu', 'Hangman', 'Galgenmännchen', 'Ahorcado', 'Impiccato', 'Varja', 'Jogo da forca', 'Hänga gubbe', 'Galgespil', 'ハングマン', '吊小人', '행맨', 'Виселица', 'الرجل المشنوق', 'Spânzurătoarea'),
 ('Boston', 'Boston', 'Boston', 'Boston', 'Boston', 'Boston', 'Boston', 'Boston', 'Boston', 'ボストン', '波士顿', '보스턴', 'Бостон', 'بوسطن', 'Boston'),
 ('Bouton 1 : choisir, ouvrir', 'Button 1: select, open', 'Taste 1: auswählen, öffnen', 'Botón 1: elegir, abrir', 'Pulsante 1: scegli, apri', 'Butoni 1: zgjidh, hap', 'Botão 1: selecionar, abrir', 'Knapp 1: markera, öppna', 'Knap 1: markér, åbn', 'ボタン 1: 選択、開く', '按钮 1: 选择、打开', '버튼 1: 선택, 열기', 'Кнопка 1: выбор, открытие', 'الزر 1: تحديد، فتح', 'Buton 1: selectare, deschidere'),
 ('Bouton 2 : menus, glisser', 'Button 2: menus, drag', 'Taste 2: Menüs, ziehen', 'Botón 2: menús, arrastrar', 'Pulsante 2: menu, trascina', 'Butoni 2: menu, tërhiq', 'Botão 2: menus, arrastar', 'Knapp 2: menyer, dra', 'Knap 2: menuer, træk', 'ボタン 2: メニュー、ドラッグ', '按钮 2: 菜单、拖动', '버튼 2: 메뉴, 끌기', 'Кнопка 2: меню, перенос', 'الزر 2: القوائم، السحب', 'Buton 2: meniuri, tragere'),
 ('Brésil', 'Brazil', 'Brasilien', 'Brasil', 'Brasile', 'Brazili', 'Brasil', 'Brasilien', 'Brasilien', 'ブラジル', '巴西', '브라질', 'Бразилия', 'البرازيل', 'Brazilia'),
 ('Bronze', 'Bronze', 'Bronze', 'Bronce', 'Bronzo', 'Bronz', 'Bronze', 'Brons', 'Bronze', '銅', '铜牌', '동', 'Бронза', 'برونز', 'Bronz'),
 ('Broyeur', 'Shredder', 'Reißwolf', 'Trituradora', 'Tritadocumenti', 'Grirësi', 'Triturador', 'Dokumentförstörare', 'Makulator', 'シュレッダー', '碎纸机', '파쇄기', 'Шредер', 'آلة التمزيق', 'Distrugător'),
 ('Brun', 'Brown', 'Braun', 'Marrón', 'Marrone', 'Kafe', 'Castanho', 'Brun', 'Brun', '茶', '棕色', '갈색', 'Коричневый', 'بني', 'Maro'),
 ('Bubble Shooter', 'Bubble Shooter', 'Bubble Shooter', 'Bubble Shooter', 'Bubble Shooter', 'Bubble Shooter', 'Bubble Shooter', 'Bubble Shooter', 'Bubble Shooter', 'バブルシューター', '泡泡射手', '버블 슈터', 'Bubble Shooter', 'Bubble Shooter', 'Bubble Shooter'),
 ('Bureau', 'Desktop', 'Arbeitsoberfläche', 'Escritorio', 'Scrivania', 'Desktopi', 'Área de trabalho', 'Skrivbord', 'Skrivebord', 'デスクトップ', '桌面', '바탕 화면', 'Рабочий стол', 'سطح المكتب', 'Desktop'),
 ('C:>', 'C:>', 'C:>', 'C:>', 'C:>', 'C:>', 'C:>', 'C:>', 'C:>', 'C:>', 'C:>', 'C:>', 'C:>', 'C:>', 'C:>'),
 ('C>', 'C>', 'C>', 'C>', 'C>', 'C>', 'C>', 'C>', 'C>', 'C>', 'C>', 'C>', 'C>', 'C>', 'C>'),
 ('CEMGEMS', 'CEMGEMS', 'CEMGEMS', 'CEMGEMS', 'CEMGEMS', 'CEMGEMS', 'CEMGEMS', 'CEMGEMS', 'CEMGEMS', 'CEMGEMS', 'CEMGEMS', 'CEMGEMS', 'CEMGEMS', 'CEMGEMS', 'CEMGEMS'),
 ('CHAIRGUN', 'CHAIRGUN', 'CHAIRGUN', 'CHAIRGUN', 'CHAIRGUN', 'CHAIRGUN', 'CHAIRGUN', 'CHAIRGUN', 'CHAIRGUN', 'CHAIRGUN', 'CHAIRGUN', 'CHAIRGUN', 'CHAIRGUN', 'CHAIRGUN', 'CHAIRGUN'),
 ('CLOCHE.WAV', 'CLOCHE.WAV', 'CLOCHE.WAV', 'CLOCHE.WAV', 'CLOCHE.WAV', 'CLOCHE.WAV', 'CLOCHE.WAV', 'CLOCHE.WAV', 'CLOCHE.WAV', 'CLOCHE.WAV', 'CLOCHE.WAV', 'CLOCHE.WAV', 'CLOCHE.WAV', 'CLOCHE.WAV', 'CLOCHE.WAV'),
 ('COMSOL', 'COMSOL', 'COMSOL', 'COMSOL', 'COMSOL', 'COMSOL', 'COMSOL', 'COMSOL', 'COMSOL', 'COMSOL', 'COMSOL', 'COMSOL', 'COMSOL', 'COMSOL', 'COMSOL'),
 ('Cadre de Bloc', 'Block Frame', 'Blockrahmen', 'Marco de bloques', 'Cornice di blocchi', 'Korniza e blloqeve', 'Quadro de blocos', 'Blockram', 'Blokramme', 'ブロックフレーム', '积木框架', '블록 프레임', 'Рамка блоков', 'إطار المكعبات', 'Cadru de blocuri'),
 ('Calculatrice', 'Calculator', 'Rechner', 'Calculadora', 'Calcolatrice', 'Makinë llogaritëse', 'Calculadora', 'Kalkylator', 'Lommeregner', '電卓', '计算器', '계산기', 'Калькулятор', 'الآلة الحاسبة', 'Calculator'),
 ('Calendrier', 'Calendar', 'Kalender', 'Calendario', 'Calendario', 'Kalendari', 'Calendário', 'Kalender', 'Kalender', 'カレンダー', '日历', '달력', 'Календарь', 'التقويم', 'Calendar'),
 ('Carnet d\'adresses', 'Address Book', 'Adressbuch', 'Libreta de direcciones', 'Rubrica', 'Libri i adresave', 'Livro de endereços', 'Adressbok', 'Adressebog', 'アドレス帳', '通讯录', '주소록', 'Адресная книга', 'دفتر العناوين', 'Agendă'),
 ('Caméra', 'Camera', 'Kamera', 'Cámara', 'Fotocamera', 'Kamera', 'Câmara', 'Kamera', 'Kamera', 'カメラ', '相机', '카메라', 'Камера', 'الكاميرا', 'Cameră'),
 ('Canada', 'Canada', 'Kanada', 'Canadá', 'Canada', 'Kanadaja', 'Canadá', 'Kanada', 'Canada', 'カナダ', '加拿大', '캐나다', 'Канада', 'كندا', 'Canada'),
 ('Cannonball', 'Cannonball', 'Cannonball', 'Cannonball', 'Cannonball', 'Cannonball', 'Cannonball', 'Cannonball', 'Cannonball', '人間大砲', '人体炮弹', '인간 대포', 'Пушечное ядро', 'قذيفة المدفع', 'Cannonball'),
 ('Capacités', 'Capabilities', 'Fähigkeiten', 'Capacidades', 'Capacità', 'Aftësitë', 'Capacidades', 'Kapacitet', 'Egenskaber', '機能', '功能', '기능', 'Возможности', 'الإمكانيات', 'Funcții'),
 ("Capacités de l'écran", 'Display Capabilities', 'Bildschirmfähigkeiten', 'Capacidades de pantalla', 'Capacità dello schermo', 'Aftësitë e ekranit', 'Capacidades do ecrã', 'Skärmens kapacitet', 'Skærmens egenskaber', '画面の機能', '屏幕功能', '화면 기능', 'Возможности экрана', 'إمكانيات الشاشة', 'Capabilitățile ecranului'),
 ('Cartographium', 'Cartographium', 'Cartographium', 'Cartographium', 'Cartographium', 'Cartographium', 'Cartographium', 'Cartographium', 'Cartographium', 'Cartographium', 'Cartographium', 'Cartographium', 'Cartographium', 'Cartographium', 'Cartographium'),
 ('Casse-Brique', 'Brick Breaker', 'Mauerbrecher', 'Rompeladrillos', 'Spaccamattoni', 'Thyej tullat', 'Quebra-tijolos', 'Breakout', 'Breakout', 'ブロック崩し', '打砖块', '벽돌 깨기', 'Кирпичики', 'تحطيم الطوب', 'Sparge cărămizi'),
 ('Casse-tête de flèches', 'Arrow Puzzle', 'Pfeil-Puzzle', 'Rompecabezas de flechas', 'Rompicapo di frecce', 'Enigmë me shigjeta', 'Quebra-cabeças de setas', 'Pilpussel', 'Pilepuslespil', '矢印パズル', '箭头谜题', '화살표 퍼즐', 'Головоломка со стрелками', 'لغز الأسهم', 'Puzzle cu săgeți'),
 ("Cet ordinateur est en cours d'utilisation", 'This computer is in use', 'Dieser Computer wird verwendet', 'Este equipo está en uso', 'Questo computer è in uso', 'Ky kompjuter është në përdorim', 'Este computador está em utilização', 'Datorn används', 'Denne computer er i brug', 'このコンピューターは使用中で、', '此计算机正在使用中，', '이 컴퓨터는 사용 중이며', 'Этот компьютер используется', 'هذا الحاسوب قيد الاستخدام', 'Acest computer este în uz'),
 ('Changer', 'Change', 'Ändern', 'Cambiar', 'Cambia', 'Ndrysho', 'Alterar', 'Ändra', 'Skift', '変更', '更改', '변경', 'Изменить', 'تغيير', 'Schimbă'),
 ('Client FTP', 'FTP Client', 'FTP-Client', 'Cliente FTP', 'Client FTP', 'Klient FTP', 'Cliente FTP', 'FTP-klient', 'FTP-klient', 'FTP クライアント', 'FTP 客户端', 'FTP 클라이언트', 'Клиент FTP', 'عميل FTP', 'Client FTP'),
 ('Client GitHub', 'GitHub Client', 'GitHub-Client', 'Cliente GitHub', 'Client GitHub', 'Klient GitHub', 'Cliente GitHub', 'GitHub-klient', 'GitHub-klient', 'GitHub クライアント', 'GitHub 客户端', 'GitHub 클라이언트', 'Клиент GitHub', 'عميل GitHub', 'Client GitHub'),
 ('Client Gopher', 'Gopher Client', 'Gopher-Client', 'Cliente Gopher', 'Client Gopher', 'Klient Gopher', 'Cliente Gopher', 'Gopher-klient', 'Gopher-klient', 'Gopher クライアント', 'Gopher 客户端', 'Gopher 클라이언트', 'Клиент Gopher', 'عميل Gopher', 'Client Gopher'),
 ('Client IRC', 'IRC Client', 'IRC-Client', 'Cliente IRC', 'Client IRC', 'Klient IRC', 'Cliente IRC', 'IRC-klient', 'IRC-klient', 'IRC クライアント', 'IRC 客户端', 'IRC 클라이언트', 'Клиент IRC', 'عميل IRC', 'Client IRC'),
 ('Client SSH', 'SSH Client', 'SSH-Client', 'Cliente SSH', 'Client SSH', 'Klient SSH', 'Cliente SSH', 'SSH-klient', 'SSH-klient', 'SSH クライアント', 'SSH 客户端', 'SSH 클라이언트', 'Клиент SSH', 'عميل SSH', 'Client SSH'),
 ('Client SourceForge', 'SourceForge Client', 'SourceForge-Client', 'Cliente SourceForge', 'Client SourceForge', 'Klient SourceForge', 'Cliente SourceForge', 'SourceForge-klient', 'SourceForge-klient', 'SourceForge クライアント', 'SourceForge 客户端', 'SourceForge 클라이언트', 'Клиент SourceForge', 'عميل SourceForge', 'Client SourceForge'),
 ('Client SVN', 'SVN Client', 'SVN-Client', 'Cliente SVN', 'Client SVN', 'Klient SVN', 'Cliente SVN', 'SVN-klient', 'SVN-klient', 'SVN クライアント', 'SVN 客户端', 'SVN 클라이언트', 'Клиент SVN', 'عميل SVN', 'Client SVN'),
 ('Client Torrent', 'Torrent Client', 'Torrent-Client', 'Cliente Torrent', 'Client Torrent', 'Klient Torrent', 'Cliente Torrent', 'Torrent-klient', 'Torrent-klient', 'Torrent クライアント', 'Torrent 客户端', 'Torrent 클라이언트', 'Клиент Torrent', 'عميل Torrent', 'Client Torrent'),
 ('Client Usenet', 'Usenet Client', 'Usenet-Client', 'Cliente Usenet', 'Client Usenet', 'Klient Usenet', 'Cliente Usenet', 'Usenet-klient', 'Usenet-klient', 'Usenet クライアント', 'Usenet 客户端', 'Usenet 클라이언트', 'Клиент Usenet', 'عميل Usenet', 'Client Usenet'),
 ('Coller', 'Paste', 'Einfügen', 'Pegar', 'Incolla', 'Ngjit', 'Colar', 'Klistra in', 'Sæt ind', '貼り付け', '粘贴', '붙여넣기', 'Вставить', 'لصق', 'Lipește'),
 ('Coller le ra~ccourci', 'Paste s~hortcut', 'Verknüpfung ~einfügen', 'Pegar acceso ~directo', 'Incolla ~collegamento', 'Ngjit shkur~toren', 'Colar o ~atalho', 'Klistra in ~genväg', 'Sæt ~genvej ind', 'ショートカットの貼り付け(~S)', '粘贴快捷方式(~S)', '바로 가기 붙여넣기(~S)', 'Вставить ~ярлык', 'لصق الاختصار(~T)', 'Lipește ~scurtătura'),
 ('Comète', 'Comet', 'Komet', 'Cometa', 'Cometa', 'Kometa', 'Cometa', 'Komet', 'Komet', '彗星', '彗星', '혜성', 'Комета', 'المذنب', 'Cometă'),
 ('Commandement des missiles', 'Missile Defense', 'Raketenabwehr', 'Defensa antimisiles', 'Difesa missilistica', 'Komanda e raketave', 'Comando de mísseis', 'Robotförsvar', 'Missilkommando', 'ミサイル司令部', '导弹指挥', '미사일 사령부', 'Ракетная оборона', 'قيادة الصواريخ', 'Apărare antirachetă'),
 ('Compteur de décibels', 'Decibel Meter', 'Dezibelmesser', 'Medidor de decibelios', 'Misuratore di decibel', 'Matës decibelësh', 'Medidor de decibéis', 'Decibelmätare', 'Decibelmåler', 'デシベルメーター', '分贝计', '데시벨 측정기', 'Децибелметр', 'مقياس الديسيبل', 'Decibelmetru'),
 ('Compteur Geiger', 'Geiger Counter', 'Geigerzähler', 'Contador Geiger', 'Contatore Geiger', 'Numëruesi Geiger', 'Contador Geiger', 'Geigermätare', 'Geigertæller', 'ガイガーカウンター', '盖革计数器', '가이거 계수기', 'Счётчик Гейгера', 'عداد جايجر', 'Contor Geiger'),
 ('Configuration', 'Setup', 'Konfiguration', 'Configuración', 'Configurazione', 'Konfigurimi', 'Configuração', 'Konfiguration', 'Konfiguration', '構成', '配置', '구성', 'Настройка', 'التكوين', 'Configurare'),
 ('Configuration des boutons :', 'Button setup:', 'Tastenbelegung:', 'Configuración de botones:', 'Configurazione pulsanti:', 'Konfigurimi i butonave:', 'Configuração dos botões:', 'Knappkonfiguration:', 'Knapkonfiguration:', 'ボタンの構成:', '按钮配置:', '버튼 구성:', 'Назначение кнопок:', 'تكوين الأزرار:', 'Setare butoane:'),
 ('Configuration du système', 'System Setup', 'Systemkonfiguration', 'Configuración del sistema', 'Configurazione del sistema', 'Konfigurimi i sistemit', 'Configuração do sistema', 'Systemkonfiguration', 'Systemkonfiguration', 'システム設定', '系统设置', '시스템 설정', 'Настройка системы', 'تكوين النظام', 'Configurare sistem'),
 ('Confirmations', 'Confirmations', 'Bestätigungen', 'Confirmaciones', 'Conferme', 'Konfirmimet', 'Confirmações', 'Bekräftelser', 'Bekræftelser', '確認', '确认', '확인', 'Подтверждения', 'التأكيدات', 'Confirmări'),
 ('Connexion Bureau à distance', 'Remote Desktop Connection', 'Remotedesktopverbindung', 'Conexión a Escritorio remoto', 'Connessione Desktop remoto', 'Lidhje me desktop në distancë', 'Ligação de ambiente remoto', 'Fjärrskrivbordsanslutning', 'Fjernskrivebordsforbindelse', 'リモートデスクトップ接続', '远程桌面连接', '원격 데스크톱 연결', 'Удаленный рабочий стол', 'اتصال سطح المكتب البعيد', 'Conexiune desktop la distanță'),
 ('Convertisseur de format vidéo', 'Video Format Converter', 'Videoformat-Konverter', 'Conversor de formato de vídeo', 'Convertitore formato video', 'Konvertues formati video', 'Conversor de formato de vídeo', 'Videoformatkonverterare', 'Videoformatkonverter', 'ビデオ形式変換', '视频格式转换器', '비디오 형식 변환기', 'Конвертер видеоформатов', 'محول تنسيقات الفيديو', 'Convertor format video'),
 ('Copie de disque', 'Disk Copy', 'Datenträger kopieren', 'Copia de disco', 'Copia disco', 'Kopjim disku', 'Cópia de disco', 'Diskkopiering', 'Diskkopiering', 'ディスクのコピー', '磁盘复制', '디스크 복사', 'Копирование диска', 'نسخ القرص', 'Copiere disc'),
 ('CorailDRAW', 'CorailDRAW', 'CorailDRAW', 'CorailDRAW', 'CorailDRAW', 'CorailDRAW', 'CorailDRAW', 'CorailDRAW', 'CorailDRAW', 'CorailDRAW', 'CorailDRAW', 'CorailDRAW', 'CorailDRAW', 'CorailDRAW', 'CorailDRAW'),
 ('Couleur du fond du bureau :', 'Desktop background color:', 'Hintergrundfarbe des Desktops:', 'Color de fondo del escritorio:', 'Colore di sfondo della scrivania:', 'Ngjyra e sfondit të desktopit:', 'Cor do fundo do ambiente:', 'Skrivbordets bakgrundsfärg:', 'Skrivebordets baggrundsfarve:', 'デスクトップの背景色:', '桌面背景颜色:', '바탕 화면 배경색:', 'Цвет фона рабочего стола:', 'لون خلفية سطح المكتب:', 'Culoarea fundalului desktopului:'),
 ('Couleurs :', 'Colors:', 'Farben:', 'Colores:', 'Colori:', 'Ngjyrat:', 'Cores:', 'Färger:', 'Farver:', '色:', '颜色:', '색:', 'Цвета:', 'الألوان:', 'Culori:'),
 ('Couleurs du bureau', 'Desktop Colors', 'Desktop-Farben', 'Colores del escritorio', 'Colori della scrivania', 'Ngjyrat e desktopit', 'Cores do ambiente', 'Skrivbordsfärger', 'Skrivebordsfarver', 'デスクトップの色', '桌面颜色', '바탕 화면 색', 'Цвета рабочего стола', 'ألوان سطح المكتب', 'Culori desktop'),
 ('Coureur de filons', 'Lode Chaser', 'Erzader-Läufer', 'Corredor de vetas', 'Corridore di filoni', 'Vrapuesi i damarëve', 'Corredor de filões', 'Guldgrävaren', 'Guldgraveren', '鉱脈ランナー', '淘金者', '광맥 러너', 'Золотоискатель', 'عداء المناجم', 'Goana după aur'),
 ('Courte', 'Short', 'Kurz', 'Corta', 'Corta', 'E shkurtër', 'Curta', 'Kort', 'Kort', '短い', '短', '짧게', 'Короткий', 'قصير', 'Scurtă'),
 ('Co~pier le disque...', 'Cop~y disk...', 'Datenträger ~kopieren...', 'Co~piar disco...', 'Co~pia disco...', '~Kopjo diskun...', 'Co~piar o disco...', '~Kopiera disk...', '~Kopiér disk...', 'ディスクのコピー(~Y)...', '复制磁盘(~Y)...', '디스크 복사(~Y)...', 'Копировать ~диск...', 'نسخ القرص(~C)...', 'Co~piază discul...'),
 ('Craps', 'Craps', 'Craps', 'Craps', 'Craps', 'Craps', 'Craps', 'Craps', 'Craps', 'クラップス', '花旗骰', '크랩스', 'Крэпс', 'كرابس', 'Craps'),
 ('Créer un ~autre', 'Create ~another', 'Weiteres ~erstellen', 'Crear ~otro', 'Crea ~un altro', 'Krijo një ~tjetër', 'Criar ~outro', 'Skapa ~en till', 'Opret ~en til', 'もう1つ作成(~A)', '再创建一个(~A)', '하나 더 만들기(~A)', 'Создать дру~гой', 'إنشاء آخر(~N)', 'Creează ~altul'),
 ('Créer un ~raccourci', 'Create ~shortcut', 'Verknüpfung ~erstellen', 'Crear ~acceso directo', 'Crea ~collegamento', 'Krijo një ~shkurtore', 'Criar um ~atalho', 'Skapa ~genväg', 'Opret ~genvej', 'ショートカットの作成(~S)', '创建快捷方式(~S)', '바로 가기 만들기(~S)', 'Создать ~ярлык', 'إنشاء اختصار(~R)', 'Creează ~scurtătură'),
 ('Croque-Bonbons', 'Candy Muncher', 'Bonbonfresser', 'Come-caramelos', 'Mangiacaramelle', 'Ngrënësi i karameleve', 'Come-Doces', 'Godisätaren', 'Slikæderen', 'キャンディイーター', '吃糖果', '사탕 먹기', 'Пожиратель конфет', 'آكل الحلوى', 'Mănâncă-bomboane'),
 ('Cuisiner', 'Cooking', 'Kochen', 'Cocinar', 'Cucinare', 'Gatim', 'Cozinhar', 'Laga mat', 'Madlavning', '料理', '烹饪', '요리', 'Кулинария', 'الطبخ', 'Gătit'),
 ('Cyan', 'Cyan', 'Cyan', 'Cian', 'Ciano', 'Cian', 'Ciano', 'Cyan', 'Cyan', 'シアン', '青色', '청록', 'Голубой', 'سماوي', 'Cyan'),
 ('Cyan foncé', 'Dark Cyan', 'Dunkelcyan', 'Cian oscuro', 'Ciano scuro', 'Cian i errët', 'Ciano escuro', 'Mörk cyan', 'Mørk cyan', '濃いシアン', '深青色', '진한 청록', 'Темно-голубой', 'سماوي داكن', 'Cyan închis'),
 ('DEMARRE.WAV', 'DEMARRE.WAV', 'DEMARRE.WAV', 'DEMARRE.WAV', 'DEMARRE.WAV', 'DEMARRE.WAV', 'DEMARRE.WAV', 'DEMARRE.WAV', 'DEMARRE.WAV', 'DEMARRE.WAV', 'DEMARRE.WAV', 'DEMARRE.WAV', 'DEMARRE.WAV', 'DEMARRE.WAV', 'DEMARRE.WAV'),
 ('DOS plein écran', 'DOS Full Screen', 'DOS-Vollbild', 'DOS pantalla completa', 'DOS a schermo intero', 'DOS në ekran të plotë', 'DOS em ecrã inteiro', 'DOS i helskärm', 'DOS i fuld skærm', 'DOS 全画面', 'DOS 全屏', 'DOS 전체 화면', 'DOS на весь экран', 'DOS ملء الشاشة', 'DOS pe tot ecranul'),
 ('Dames', 'Checkers', 'Dame', 'Damas', 'Dama', 'Damë', 'Damas', 'Dam', 'Dam', 'チェッカー', '跳棋', '체커', 'Шашки', 'الداما', 'Dame'),
 ('Danemark', 'Denmark', 'Dänemark', 'Dinamarca', 'Danimarca', 'Danimarka', 'Dinamarca', 'Danmark', 'Danmark', 'デンマーク', '丹麦', '덴마크', 'Дания', 'الدنمارك', 'Danemarca'),
 ('Date', 'Date', 'Datum', 'Fecha', 'Data', 'Data', 'Data', 'Datum', 'Dato', '日付', '日期', '날짜', 'Дата', 'التاريخ', 'Dată'),
 ('Décimales :', 'Decimals:', 'Dezimalstellen:', 'Decimales:', 'Decimali:', 'Shifra dhjetore:', 'Casas decimais:', 'Decimaler:', 'Decimaler:', '小数桁数:', '小数位数:', '소수 자릿수:', 'Дробных знаков:', 'المنازل العشرية:', 'Zecimale:'),
 ('Demander une confirmation avant :', 'Confirm before:', 'Bestätigung anfordern vor:', 'Pedir confirmación antes de:', 'Chiedi conferma prima di:', 'Kërko konfirmim para:', 'Pedir confirmação antes de:', 'Begär bekräftelse före:', 'Bed om bekræftelse før:', '次の操作の前に確認する:', '以下操作前要求确认:', '다음 작업 전에 확인:', 'Запрашивать подтверждение перед:', 'طلب التأكيد قبل:', 'Confirmă înainte de:'),
 ('C++ Developer', 'C++ Developer', 'C++ Developer', 'C++ Developer', 'C++ Developer', 'C++ Developer', 'C++ Developer', 'C++ Developer', 'C++ Developer', 'C++ Developer', 'C++ Developer', 'C++ Developer', 'C++ Developer', 'C++ Developer', 'C++ Developer'),
 ('Rust Developer', 'Rust Developer', 'Rust Developer', 'Rust Developer', 'Rust Developer', 'Rust Developer', 'Rust Developer', 'Rust Developer', 'Rust Developer', 'Rust Developer', 'Rust Developer', 'Rust Developer', 'Rust Developer', 'Rust Developer', 'Rust Developer'),
 ('Cobol Developer', 'Cobol Developer', 'Cobol Developer', 'Cobol Developer', 'Cobol Developer', 'Cobol Developer', 'Cobol Developer', 'Cobol Developer', 'Cobol Developer', 'Cobol Developer', 'Cobol Developer', 'Cobol Developer', 'Cobol Developer', 'Cobol Developer', 'Cobol Developer'),
 ('Davidson Project', 'Davidson Project', 'Davidson Project', 'Davidson Project', 'Davidson Project', 'Davidson Project', 'Davidson Project', 'Davidson Project', 'Davidson Project', 'Davidson Project', 'Davidson Project', 'Davidson Project', 'Davidson Project', 'Davidson Project', 'Davidson Project'),
 ('Dessin de chimie', 'Chemistry Drawing', 'Chemie-Zeichnung', 'Dibujo químico', 'Disegno chimico', 'Vizatim kimik', 'Desenho de química', 'Kemiritning', 'Kemitegning', '化学構造図', '化学绘图', '화학 그리기', 'Химические схемы', 'الرسم الكيميائي', 'Desen chimic'),
 ('Developer Kit', 'Developer Kit', 'Developer Kit', 'Developer Kit', 'Developer Kit', 'Developer Kit', 'Developer Kit', 'Developer Kit', 'Developer Kit', '開発者キット', '开发工具包', '개발자 키트', 'Developer Kit', 'Developer Kit', 'Developer Kit'),
 ('Document ~HTML', '~HTML document', '~HTML-Dokument', 'Documento ~HTML', 'Documento ~HTML', 'Dokument ~HTML', 'Documento ~HTML', '~HTML-dokument', '~HTML-dokument', 'HTML 文書(~H)', 'HTML 文档(~H)', 'HTML 문서(~H)', '~Документ HTML', 'مستند HTML(~H)', 'Document ~HTML'),
 ('Document ~texte', '~Text document', '~Textdokument', 'Documento de ~texto', 'Documento di ~testo', 'Dokument ~teksti', 'Documento de ~texto', '~Textdokument', '~Tekstdokument', 'テキスト文書(~T)', '文本文档(~T)', '텍스트 문서(~T)', '~Текстовый документ', 'مستند نصي(~T)', 'Document ~text'),
 ('Dominos', 'Dominoes', 'Domino', 'Dominó', 'Domino', 'Domino', 'Dominó', 'Domino', 'Domino', 'ドミノ', '多米诺骨牌', '도미노', 'Домино', 'الدومينو', 'Domino'),
 ('Dossier', 'Folder', 'Ordner', 'Carpeta', 'Cartella', 'Dosje', 'Pasta', 'Mapp', 'Mappe', 'フォルダー', '文件夹', '폴더', 'Папка', 'مجلد', 'Dosar'),
 ('Double clic', 'Double-click', 'Doppelklick', 'Doble clic', 'Doppio clic', 'Klikim i dyfishtë', 'Duplo clique', 'Dubbelklick', 'Dobbeltklik', 'ダブルクリック', '双击', '두 번 클릭', 'Двойной щелчок', 'النقر المزدوج', 'Dublu clic'),
 ("Double clic : faites glisser le curseur, puis double-cliquez dans la zone d'essai (elle change de couleur si le double clic est reconnu). Vitesse de déplacement : distance parcourue par le pointeur pour un même mouvement de la souris.", 'Double-click: drag the slider, then double-click in the test area (it changes color if the double-click is recognized). Tracking speed: distance the pointer travels for the same mouse movement.', 'Doppelklick: Regler ziehen, dann im Testbereich doppelklicken (er ändert die Farbe, wenn der Doppelklick erkannt wird). Zeigergeschwindigkeit: Weg des Zeigers bei gleicher Mausbewegung.', 'Doble clic: mueva el control y haga doble clic en la zona de prueba (cambia de color si se reconoce el doble clic). Velocidad del puntero: distancia recorrida por el puntero para un mismo movimiento del ratón.', "Doppio clic: trascinare il cursore, poi fare doppio clic nell'area di prova (cambia colore se il doppio clic è riconosciuto). Velocità del puntatore: distanza percorsa dal puntatore per uno stesso movimento del mouse.", 'Klikim i dyfishtë: lëvizni rrëshqitësin, pastaj klikoni dy herë në zonën e provës (ndryshon ngjyrë nëse klikimi njihet). Shpejtësia: distanca që përshkon treguesi për të njëjtën lëvizje të miut.', 'Duplo clique: mova o cursor e faça duplo clique na zona de teste (muda de cor se o duplo clique for reconhecido). Velocidade: distância percorrida pelo ponteiro para um mesmo movimento do rato.', 'Dubbelklick: dra reglaget och dubbelklicka sedan i testytan (den byter färg om dubbelklicket känns igen). Hastighet: hur långt pekaren flyttas för samma rörelse med musen.', 'Dobbeltklik: træk skyderen, og dobbeltklik derefter i testfeltet (det skifter farve, hvis dobbeltklikket genkendes). Hastighed: hvor langt markøren flytter sig for samme bevægelse af musen.', 'ダブルクリック: スライダーを動かし、テスト領域をダブルクリックします (認識されると色が変わります)。移動速度: 同じマウスの動きでポインターが移動する距離。', '双击: 拖动滑块，然后在测试区域中双击 (识别到双击时该区域会变色)。移动速度: 鼠标移动相同时指针移动的距离。', '두 번 클릭: 슬라이더를 끈 다음 테스트 영역을 두 번 클릭하십시오(인식되면 색이 바뀝니다). 이동 속도: 같은 마우스 움직임에 포인터가 이동하는 거리.', 'Двойной щелчок: передвиньте ползунок и дважды щелкните в области проверки (она меняет цвет, если двойной щелчок распознан). Скорость перемещения: расстояние, проходимое указателем при одном и том же движении мыши.', 'النقر المزدوج: حرك المؤشر المنزلق ثم انقر نقرا مزدوجا في منطقة الاختبار (يتغير لونها إذا تم التعرف على النقر المزدوج). سرعة الحركة: المسافة التي يقطعها المؤشر لنفس حركة الفأرة.', 'Dublu clic: trageți cursorul, apoi faceți dublu clic în zona de test (își schimbă culoarea dacă dublul clic este recunoscut). Viteză de deplasare: distanța parcursă de indicator pentru aceeași mișcare a mouse-ului.'),
 ('Échecs', 'Chess', 'Schach', 'Ajedrez', 'Scacchi', 'Shah', 'Xadrez', 'Schack', 'Skak', 'チェス', '国际象棋', '체스', 'Шахматы', 'الشطرنج', 'Șah'),
 ('Écran', 'Display', 'Bildschirm', 'Pantalla', 'Schermo', 'Ekrani', 'Ecrã', 'Skärm', 'Skærm', '画面', '屏幕', '화면', 'Экран', 'الشاشة', 'Ecran'),
 ('Éditeur Hex', 'Hex Editor', 'Hex-Editor', 'Editor hexadecimal', 'Editor esadecimale', 'Redaktor Hex', 'Editor hexadecimal', 'Hexredigerare', 'Hex-editor', '16進エディター', '十六进制编辑器', '16진 편집기', 'Hex-редактор', 'محرر Hex', 'Editor hex'),
 ('Entrée', 'Input', 'Eingabe', 'Entrada', 'Input', 'Hyrja', 'Entrada', 'Indata', 'Input', '入力', '输入', '입력', 'Ввод', 'الإدخال', 'Intrare'),
 ('Espagne', 'Spain', 'Spanien', 'España', 'Spagna', 'Spanja', 'Espanha', 'Spanien', 'Spanien', 'スペイン', '西班牙', '스페인', 'Испания', 'إسبانيا', 'Spania'),
 ('Essai OpenGL', 'OpenGL Test', 'OpenGL-Test', 'Prueba OpenGL', 'Test OpenGL', 'Provë OpenGL', 'Teste OpenGL', 'OpenGL-test', 'OpenGL-test', 'OpenGL テスト', 'OpenGL 测试', 'OpenGL 테스트', 'Тест OpenGL', 'اختبار OpenGL', 'Test OpenGL'),
 ('Essai ici', 'Test here', 'Hier testen', 'Probar aquí', 'Prova qui', 'Provoni këtu', 'Teste aqui', 'Testa här', 'Test her', 'ここでテスト', '在此测试', '여기서 테스트', 'Проба здесь', 'اختبر هنا', 'Test aici'),
 ('Émulateur PC', 'PC Emulator', 'PC-Emulator', 'Emulador de PC', 'Emulatore PC', 'Emulator PC', 'Emulador de PC', 'PC-emulator', 'PC-emulator', 'PCエミュレーター', 'PC 模拟器', 'PC 에뮬레이터', 'Эмулятор ПК', 'محاكي الحاسوب الشخصي', 'Emulator PC'),
 ('États-Unis', 'United States', 'Vereinigte Staaten', 'Estados Unidos', 'Stati Uniti', 'Shtetet e Bashkuara', 'Estados Unidos', 'USA', 'USA', 'アメリカ合衆国', '美国', '미국', 'США', 'الولايات المتحدة', 'Statele Unite'),
 ('Excavateur', 'Excavator', 'Bagger', 'Excavadora', 'Escavatore', 'Ekskavatori', 'Escavadora', 'Grävmaskin', 'Gravemaskine', '掘削機', '挖掘机', '굴착기', 'Экскаватор', 'الحفار', 'Excavator'),
 ('Excelsior', 'Excelsior', 'Excelsior', 'Excelsior', 'Excelsior', 'Excelsior', 'Excelsior', 'Excelsior', 'Excelsior', 'Excelsior', 'Excelsior', 'Excelsior', 'Excelsior', 'Excelsior', 'Excelsior'),
 ('Explorateur OS2-Zero', 'OS2-Zero Explorer', 'OS2-Zero-Explorer', 'Explorador OS2-Zero', 'Esploratore OS2-Zero', 'Eksploruesi OS2-Zero', 'Explorador OS2-Zero', 'OS2-Zero Utforskaren', 'OS2-Zero Stifinder', 'OS2-Zero エクスプローラー', 'OS2-Zero 资源管理器', 'OS2-Zero 탐색기', 'Проводник OS2-Zero', 'مستكشف OS2-Zero', 'Exploratorul OS2-Zero'),
 ('Fenêtre', 'Window', 'Fenster', 'Ventana', 'Finestra', 'Dritarja', 'Janela', 'Fönster', 'Vindue', 'ウィンドウ', '窗口', '창', 'Окно', 'النافذة', 'Fereastră'),
 ('Fenêtre DOS', 'DOS Window', 'DOS-Fenster', 'Ventana DOS', 'Finestra DOS', 'Dritare DOS', 'Janela DOS', 'DOS-fönster', 'DOS-vindue', 'DOS ウィンドウ', 'DOS 窗口', 'DOS 창', 'Окно DOS', 'نافذة DOS', 'Fereastră DOS'),
 ('Fenêtre OS/2', 'OS/2 Window', 'OS/2-Fenster', 'Ventana OS/2', 'Finestra OS/2', 'Dritare OS/2', 'Janela OS/2', 'OS/2-fönster', 'OS/2-vindue', 'OS/2 ウィンドウ', 'OS/2 窗口', 'OS/2 창', 'Окно OS/2', 'نافذة OS/2', 'Fereastră OS/2'),
 ('Fermer la session...', 'Log off...', 'Abmelden...', 'Cerrar sesión...', 'Disconnetti...', 'Mbyll seancën...', 'Terminar sessão...', 'Logga ut...', 'Log af...', 'ログオフ...', '注销...', '로그오프...', 'Завершить сеанс...', 'تسجيل الخروج...', 'Deconectare...'),
 ('Fortran 77 Developer', 'Fortran 77 Developer', 'Fortran 77 Developer', 'Fortran 77 Developer', 'Fortran 77 Developer', 'Fortran 77 Developer', 'Fortran 77 Developer', 'Fortran 77 Developer', 'Fortran 77 Developer', 'Fortran 77 Developer', 'Fortran 77 Developer', 'Fortran 77 Developer', 'Fortran 77 Developer', 'Fortran 77 Developer', 'Fortran 77 Developer'),
 ('Fichier de commandes', 'Command File', 'Befehlsdatei', 'Archivo de comandos', 'File comandi', 'Skedar komandash', 'Ficheiro de comandos', 'Kommandofil', 'Kommandofil', 'コマンドファイル', '命令文件', '명령 파일', 'Командный файл', 'ملف أوامر', 'Fișier de comenzi'),
 ('Fichier de données', 'Data File', 'Datendatei', 'Archivo de datos', 'File di dati', 'Skedar të dhënash', 'Ficheiro de dados', 'Datafil', 'Datafil', 'データファイル', '数据文件', '데이터 파일', 'Файл данных', 'ملف بيانات', 'Fișier de date'),
 ('Finlande', 'Finland', 'Finnland', 'Finlandia', 'Finlandia', 'Finlanda', 'Finlândia', 'Finland', 'Finland', 'フィンランド', '芬兰', '핀란드', 'Финляндия', 'فنلندا', 'Finlanda'),
 ('Flight', 'Flight', 'Flight', 'Flight', 'Flight', 'Flight', 'Flight', 'Flight', 'Flight', 'フライト', '飞行', '비행', 'Flight', 'Flight', 'Flight'),
 ("Format de l'heure :", 'Time format:', 'Zeitformat:', 'Formato de hora:', 'Formato ora:', 'Formati i orës:', 'Formato da hora:', 'Tidsformat:', 'Tidsformat:', '時刻の形式:', '时间格式:', '시간 형식:', 'Формат времени:', 'تنسيق الوقت:', 'Format oră:'),
 ('Formatage', 'Format', 'Formatieren', 'Formatear', 'Formattazione', 'Formatimi', 'Formatação', 'Formatering', 'Formatering', 'フォーマット', '格式化', '포맷', 'Форматирование', 'التهيئة', 'Formatare'),
 ('France', 'France', 'Frankreich', 'Francia', 'Francia', 'Franca', 'França', 'Frankrike', 'Frankrig', 'フランス', '法国', '프랑스', 'Франция', 'فرنسا', 'Franța'),
 ('FreeCell', 'FreeCell', 'FreeCell', 'FreeCell', 'FreeCell', 'FreeCell', 'FreeCell', 'FreeCell', 'FreeCell', 'フリーセル', '空当接龙', '프리셀', 'FreeCell', 'FreeCell', 'FreeCell'),
 ('Fréquence de balayage :', 'Refresh rate:', 'Bildwiederholrate:', 'Frecuencia de barrido:', 'Frequenza di aggiornamento:', 'Frekuenca e skanimit:', 'Frequência de varrimento:', 'Uppdateringsfrekvens:', 'Opdateringshastighed:', 'リフレッシュレート:', '刷新频率:', '재생 빈도:', 'Частота развертки:', 'معدل التحديث:', 'Frecvență:'),
 ('Zero GW-BASIC', 'Zero GW-BASIC', 'Zero GW-BASIC', 'Zero GW-BASIC', 'Zero GW-BASIC', 'Zero GW-BASIC', 'Zero GW-BASIC', 'Zero GW-BASIC', 'Zero GW-BASIC', 'Zero GW-BASIC', 'Zero GW-BASIC', 'Zero GW-BASIC', 'Zero GW-BASIC', 'Zero GW-BASIC', 'Zero GW-BASIC'),
 ('Général', 'General', 'Allgemein', 'General', 'Generale', 'Të përgjithshme', 'Geral', 'Allmänt', 'Generelt', '一般', '常规', '일반', 'Общие', 'عام', 'General'),
 ('Gestionnaire de périphériques', 'Device Manager', 'Geräte-Manager', 'Administrador de dispositivos', 'Gestione dispositivi', 'Menaxheri i pajisjeve', 'Gestor de dispositivos', 'Enhetshanteraren', 'Enhedshåndtering', 'デバイスマネージャー', '设备管理器', '장치 관리자', 'Диспетчер устройств', 'إدارة الأجهزة', 'Manager dispozitive'),
 ('Gestionnaire des tâches', 'Task Manager', 'Task-Manager', 'Administrador de tareas', 'Gestione attività', 'Menaxheri i detyrave', 'Gestor de tarefas', 'Aktivitetshanteraren', 'Jobliste', 'タスクマネージャー', '任务管理器', '작업 관리자', 'Диспетчер задач', 'إدارة المهام', 'Manager activități'),
 ('Glisser-déposer :', 'Drag and drop:', 'Ziehen und Ablegen:', 'Arrastrar y soltar:', 'Trascinamento:', 'Tërhiq e lësho:', 'Arrastar e largar:', 'Dra och släpp:', 'Træk og slip:', 'ドラッグ&ドロップ:', '拖放:', '끌어서 놓기:', 'Перетаскивание:', 'السحب والإفلات:', 'Tragere și plasare:'),
 ('Glissez un objet sur le broyeur (bouton 2 de la souris) pour le supprimer.', 'Drag an object onto the shredder (mouse button 2) to delete it.', 'Ziehen Sie ein Objekt auf den Reißwolf (Maustaste 2), um es zu löschen.', 'Arrastre un objeto a la trituradora (botón 2 del ratón) para eliminarlo.', 'Trascinare un oggetto sul tritadocumenti (pulsante 2 del mouse) per eliminarlo.', 'Tërhiqni një objekt mbi grirësin (butoni 2 i miut) për ta fshirë.', 'Arraste um objeto para o triturador (botão 2 do rato) para o eliminar.', 'Dra ett objekt till dokumentförstöraren (musknapp 2) för att ta bort det.', 'Træk et objekt hen på makulatoren (museknap 2) for at slette det.', 'オブジェクトを削除するには、シュレッダーにドラッグします (マウス・ボタン 2)。', '将对象拖到碎纸机上 (鼠标按钮 2) 即可删除。', '개체를 삭제하려면 파쇄기로 끌어 놓으십시오(마우스 버튼 2).', 'Перетащите объект на шредер (кнопкой 2 мыши), чтобы удалить его.', 'اسحب كائنا إلى آلة التمزيق (زر الفأرة 2) لحذفه.', 'Trageți un obiect pe distrugător (butonul 2 al mouse-ului) pentru a-l șterge.'),
 ('Globule blanc', 'White Blood Cell', 'Weißes Blutkörperchen', 'Glóbulo blanco', 'Globulo bianco', 'Rruazë e bardhë', 'Glóbulo branco', 'Vit blodkropp', 'Hvidt blodlegeme', '白血球', '白细胞', '백혈구', 'Лейкоцит', 'كرية الدم البيضاء', 'Globulă albă'),
 ('Golf', 'Golf', 'Golf', 'Golf', 'Golf', 'Golf', 'Golfe', 'Golf', 'Golf', 'ゴルフ', '高尔夫', '골프', 'Гольф', 'الغولف', 'Golf'),
 ('Grenouille', 'Frog', 'Frosch', 'Rana', 'Rana', 'Bretkosa', 'Rã', 'Grodan', 'Frøen', 'カエル', '青蛙', '개구리', 'Лягушка', 'الضفدع', 'Broască'),
 ('Grep pour OS2Zero', 'Grep for OS2Zero', 'Grep für OS2Zero', 'Grep para OS2Zero', 'Grep per OS2Zero', 'Grep për OS2Zero', 'Grep para OS2Zero', 'Grep för OS2Zero', 'Grep til OS2Zero', 'OS2Zero 用 Grep', 'OS2Zero 版 Grep', 'OS2Zero용 Grep', 'Grep для OS2Zero', 'Grep من أجل OS2Zero', 'Grep pentru OS2Zero'),
 ('Gris clair', 'Light Gray', 'Hellgrau', 'Gris claro', 'Grigio chiaro', 'Gri e çelët', 'Cinzento claro', 'Ljusgrå', 'Lysegrå', '明るい灰色', '浅灰色', '밝은 회색', 'Светло-серый', 'رمادي فاتح', 'Gri deschis'),
 ('Gris foncé', 'Dark Gray', 'Dunkelgrau', 'Gris oscuro', 'Grigio scuro', 'Gri e errët', 'Cinzento escuro', 'Mörkgrå', 'Mørkegrå', '暗い灰色', '深灰色', '진한 회색', 'Темно-серый', 'رمادي داكن', 'Gri închis'),
 ('Générateur de Fractal', 'Fractal Generator', 'Fraktalgenerator', 'Generador de fractales', 'Generatore di frattali', 'Gjenerues fraktalesh', 'Gerador de fractais', 'Fraktalgenerator', 'Fraktalgenerator', 'フラクタル生成', '分形生成器', '프랙탈 생성기', 'Генератор фракталов', 'مولد الكسوريات', 'Generator de fractali'),
 ('Générateur de Sodoku', 'Sudoku Generator', 'Sudoku-Generator', 'Generador de Sudoku', 'Generatore di Sudoku', 'Gjenerues Sudoku', 'Gerador de Sudoku', 'Sudokugenerator', 'Sudokugenerator', '数独生成', '数独生成器', '스도쿠 생성기', 'Генератор судоку', 'مولد سودوكو', 'Generator de Sudoku'),
 ('Générateur de labyrinthe', 'Maze Generator', 'Labyrinth-Generator', 'Generador de laberintos', 'Generatore di labirinti', 'Gjenerues labirintesh', 'Gerador de labirintos', 'Labyrintgenerator', 'Labyrintgenerator', '迷路生成', '迷宫生成器', '미로 생성기', 'Генератор лабиринтов', 'مولد المتاهات', 'Generator de labirint'),
 ('Générateur de mots croisés', 'Crossword Generator', 'Kreuzworträtsel-Generator', 'Generador de crucigramas', 'Generatore di cruciverba', 'Gjenerues fjalëkryqesh', 'Gerador de palavras cruzadas', 'Korsordsgenerator', 'Krydsordsgenerator', 'クロスワード生成', '填字游戏生成器', '낱말 퍼즐 생성기', 'Генератор кроссвордов', 'مولد الكلمات المتقاطعة', 'Generator de rebusuri'),
 ('Heure', 'Time', 'Uhrzeit', 'Hora', 'Ora', 'Ora', 'Hora', 'Tid', 'Klokkeslæt', '時刻', '时间', '시간', 'Время', 'الوقت', 'Oră'),
 ('Hex 2048', 'Hex 2048', 'Hex 2048', 'Hex 2048', 'Hex 2048', 'Hex 2048', 'Hex 2048', 'Hex 2048', 'Hex 2048', 'Hex 2048', 'Hex 2048', 'Hex 2048', 'Hex 2048', 'Hex 2048', 'Hex 2048'),
 ('Histoire', 'History', 'Geschichte', 'Historia', 'Storia', 'Historia', 'História', 'Historia', 'Historie', '歴史', '历史', '역사', 'История', 'التاريخ', 'Istoric'),
 ('Histoire de petite ferme', 'Little Farm Story', 'Kleine Hofgeschichte', 'Historia de una granja', 'Storia di una fattoria', 'Historia e një ferme të vogël', 'História de uma pequena quinta', 'Berättelsen om en liten gård', 'Historien om en lille gård', '小さな農場の物語', '小农场的故事', '작은 농장 이야기', 'История маленькой фермы', 'قصة مزرعة صغيرة', 'Povestea micii ferme'),
 ("Hockey - La ligne nationale de l'Arctique", 'Hockey - The Arctic National League', 'Hockey - Die Arktische Nationalliga', 'Hockey - La Liga Nacional del Ártico', 'Hockey - La Lega Nazionale Artica', 'Hokej - Liga kombëtare e Arktikut', 'Hóquei - A liga nacional do Ártico', 'Hockey - Arktiska nationalligan', 'Hockey - Den arktiske nationalliga', 'ホッケー - 北極ナショナルリーグ', '冰球 - 北极全国联赛', '하키 - 북극 내셔널 리그', 'Хоккей - Национальная лига Арктики', 'الهوكي - الدوري الوطني للقطب الشمالي', 'Hochei - Liga Națională Arctică'),
 ('Horloge', 'Clock', 'Uhr', 'Reloj', 'Orologio', 'Ora', 'Relógio', 'Klocka', 'Ur', '時計', '时钟', '시계', 'Часы', 'الساعة', 'Ceas'),
 ('Immopolis', 'Immopolis', 'Immopolis', 'Immopolis', 'Immopolis', 'Immopolis', 'Immopolis', 'Immopolis', 'Immopolis', 'Immopolis', 'Immopolis', 'Immopolis', 'Immopolis', 'Immopolis', 'Immopolis'),
 ('Imperium', 'Imperium', 'Imperium', 'Imperium', 'Imperium', 'Imperium', 'Imperium', 'Imperium', 'Imperium', 'Imperium', 'Imperium', 'Imperium', 'Imperium', 'Imperium', 'Imperium'),
 ('Impossible de déposer un objet ici.', 'An object cannot be dropped here.', 'Hier kann kein Objekt abgelegt werden.', 'No se puede soltar un objeto aquí.', 'Impossibile rilasciare un oggetto qui.', 'Nuk mund të lëshohet një objekt këtu.', 'Não é possível largar um objeto aqui.', 'Det går inte att släppa ett objekt här.', 'Et objekt kan ikke slippes her.', 'ここにはオブジェクトをドロップできません。', '无法将对象放到此处。', '여기에 개체를 놓을 수 없습니다.', 'Сюда нельзя поместить объект.', 'لا يمكن إفلات كائن هنا.', 'Aici nu se poate plasa un obiect.'),
 ('Informations système', 'System Information', 'Systeminformationen', 'Información del sistema', 'Informazioni di sistema', 'Informacion për sistemin', 'Informações do sistema', 'Systeminformation', 'Systemoplysninger', 'システム情報', '系统信息', '시스템 정보', 'Информация о системе', 'معلومات النظام', 'Informații sistem'),
 ("Invasion de l'espace", 'Space Invasion', 'Weltrauminvasion', 'Invasión espacial', 'Invasione spaziale', 'Pushtimi i hapësirës', 'Invasão do espaço', 'Rymdinvasion', 'Rumangreb', '宇宙侵略', '太空入侵', '우주 침략', 'Космическое вторжение', 'غزو الفضاء', 'Invazia spațială'),
 ('Invite de commandes OS/2', 'OS/2 Command Prompt', 'OS/2-Eingabeaufforderung', 'Indicador de comandos OS/2', 'Prompt dei comandi OS/2', 'Rreshti i komandave OS/2', 'Linha de comandos OS/2', 'OS/2-kommandotolk', 'OS/2-kommandoprompt', 'OS/2 コマンド・プロンプト', 'OS/2 命令提示符', 'OS/2 명령 프롬프트', 'Командная строка OS/2', 'موجه أوامر OS/2', 'Prompt de comandă OS/2'),
 ('Italie', 'Italy', 'Italien', 'Italia', 'Italia', 'Italia', 'Itália', 'Italien', 'Italien', 'イタリア', '意大利', '이탈리아', 'Италия', 'إيطاليا', 'Italia'),
 ('Japon', 'Japan', 'Japan', 'Japón', 'Giappone', 'Japonia', 'Japão', 'Japan', 'Japan', '日本', '日本', '일본', 'Япония', 'اليابان', 'Japonia'),
 ('Jaune', 'Yellow', 'Gelb', 'Amarillo', 'Giallo', 'E verdhë', 'Amarelo', 'Gul', 'Gul', '黄', '黄色', '노랑', 'Желтый', 'أصفر', 'Galben'),
 ('Jeux', 'Games', 'Spiele', 'Juegos', 'Giochi', 'Lojëra', 'Jogos', 'Spel', 'Spil', 'ゲーム', '游戏', '게임', 'Игры', 'الألعاب', 'Jocuri'),
 ('Jour, mois, année (JJ/MM/AAAA)', 'Day, month, year (DD/MM/YYYY)', 'Tag, Monat, Jahr (TT/MM/JJJJ)', 'Día, mes, año (DD/MM/AAAA)', 'Giorno, mese, anno (GG/MM/AAAA)', 'Dita, muaji, viti (DD/MM/VVVV)', 'Dia, mês, ano (DD/MM/AAAA)', 'Dag, månad, år (DD/MM/ÅÅÅÅ)', 'Dag, måned, år (DD/MM/ÅÅÅÅ)', '日、月、年 (DD/MM/YYYY)', '日、月、年 (DD/MM/YYYY)', '일, 월, 연 (DD/MM/YYYY)', 'День, месяц, год (ДД/ММ/ГГГГ)', 'يوم، شهر، سنة (DD/MM/YYYY)', 'Zi, lună, an (ZZ/LL/AAAA)'),
 ('Keno', 'Keno', 'Keno', 'Keno', 'Keno', 'Keno', 'Keno', 'Keno', 'Keno', 'キノ', '基诺', '키노', 'Кено', 'كينو', 'Keno'),
 ("L'Apocalypse des Smilings", 'The Smilings Apocalypse', 'Die Smilings-Apokalypse', 'El Apocalipsis de los Smilings', "L'Apocalisse degli Smilings", 'Apokalipsi i Smilings', 'O Apocalipse dos Smilings', 'Smilings apokalyps', "Smilings' apokalypse", 'Smilings の黙示録', 'Smilings 末日', 'Smilings 묵시록', 'Апокалипсис Smilings', 'قيامة Smilings', 'Apocalipsa Smilings'),
 ('L25', 'L25', 'L25', 'L25', 'L25', 'L25', 'L25', 'L25', 'L25', 'L25', 'L25', 'L25', 'L25', 'L25', 'L25'),
 ('La langue est gardée dans CONFIG.SYS', 'The language is kept in CONFIG.SYS', 'Die Sprache steht in CONFIG.SYS', 'El idioma se guarda en CONFIG.SYS', 'La lingua è salvata in CONFIG.SYS', 'Gjuha ruhet në CONFIG.SYS', 'O idioma é guardado no CONFIG.SYS', 'Språket sparas i CONFIG.SYS', 'Sproget gemmes i CONFIG.SYS', '言語は CONFIG.SYS に保存され、', '语言保存在 CONFIG.SYS 中，', '언어는 CONFIG.SYS에 저장되며', 'Язык хранится в CONFIG.SYS', 'تحفظ اللغة في CONFIG.SYS', 'Limba este păstrată în CONFIG.SYS'),
 ('Langue', 'Language', 'Sprache', 'Idioma', 'Lingua', 'Gjuha', 'Idioma', 'Språk', 'Sprog', '言語', '语言', '언어', 'Язык', 'اللغة', 'Limbă'),
 ('Langue des programmes (SET LANGUAGE=) :', 'Program language (SET LANGUAGE=):', 'Programmsprache (SET LANGUAGE=):', 'Idioma de programas (SET LANGUAGE=):', 'Lingua dei programmi (SET LANGUAGE=):', 'Gjuha e programeve (SET LANGUAGE=):', 'Idioma dos programas (SET LANGUAGE=):', 'Programmens språk (SET LANGUAGE=):', 'Programmernes sprog (SET LANGUAGE=):', 'プログラムの言語 (SET LANGUAGE=):', '程序语言 (SET LANGUAGE=):', '프로그램 언어 (SET LANGUAGE=):', 'Язык программ (SET LANGUAGE=):', 'لغة البرامج (SET LANGUAGE=):', 'Limba programelor (SET LANGUAGE=):'),
 ('Le Gestionnaire des tâches (TASKMGR.EXE) est introuvable.', 'The Task Manager (TASKMGR.EXE) cannot be found.', 'Der Task-Manager (TASKMGR.EXE) wurde nicht gefunden.', 'No se encuentra el Administrador de tareas (TASKMGR.EXE).', 'Impossibile trovare Gestione attività (TASKMGR.EXE).', 'Menaxheri i detyrave (TASKMGR.EXE) nuk u gjet.', 'O Gestor de tarefas (TASKMGR.EXE) não foi encontrado.', 'Aktivitetshanteraren (TASKMGR.EXE) hittades inte.', 'Joblisten (TASKMGR.EXE) blev ikke fundet.', 'タスクマネージャー (TASKMGR.EXE) が見つかりません。', '找不到任务管理器 (TASKMGR.EXE)。', '작업 관리자(TASKMGR.EXE)를 찾을 수 없습니다.', 'Диспетчер задач (TASKMGR.EXE) не найден.', 'تعذر العثور على إدارة المهام (TASKMGR.EXE).', 'Managerul de activități (TASKMGR.EXE) nu a fost găsit.'),
 ('Le Plombier', 'The Plumber', 'Der Klempner', 'El Fontanero', "L'Idraulico", 'Hidrauliku', 'O Canalizador', 'Rörmokaren', 'Blikkenslageren', '配管工', '管道工', '배관공', 'Водопроводчик', 'السباك', 'Instalatorul'),
 ('Lecteur A', 'Drive A', 'Laufwerk A', 'Unidad A', 'Unità A', 'Disku A', 'Unidade A', 'Enhet A', 'Drev A', 'ドライブ A', '驱动器 A', '드라이브 A', 'Дисковод A', 'محرك الأقراص A', 'Unitate A'),
 ('Lecteur MP3', 'MP3 Player', 'MP3-Player', 'Reproductor MP3', 'Lettore MP3', 'Lexues MP3', 'Leitor de MP3', 'MP3-spelare', 'MP3-afspiller', 'MP3 プレーヤー', 'MP3 播放器', 'MP3 플레이어', 'MP3-плеер', 'مشغل MP3', 'Player MP3'),
 ('Lecteurs', 'Drives', 'Laufwerke', 'Unidades', 'Unità', 'Disqet', 'Unidades', 'Enheter', 'Drev', 'ドライブ', '驱动器', '드라이브', 'Диски', 'محركات الأقراص', 'Unități'),
 ('Lent', 'Slow', 'Langsam', 'Lento', 'Lento', 'Ngadalë', 'Lento', 'Långsam', 'Langsom', '遅い', '慢', '느리게', 'Медленно', 'بطيء', 'Lent'),
 ('Les Smilings', 'The Smilings', 'Die Smilings', 'Los Smilings', 'Gli Smilings', 'Smilings', 'Os Smilings', 'Smilings', 'Smilings', 'Smilings', 'Smilings', 'Smilings', 'Smilings', 'Smilings', 'Smilings'),
 ('Les bulles du marsien', "The Martian's Bubbles", 'Die Blasen des Marsianers', 'Las burbujas del marciano', 'Le bolle del marziano', 'Flluskat e marsianit', 'As bolhas do marciano', 'Marsianens bubblor', 'Marsboens bobler', '火星人の泡', '火星人的泡泡', '화성인의 거품', 'Пузыри марсианина', 'فقاعات المريخي', 'Bulele marțianului'),
 ("Les jeux d'hiver", 'Winter Games', 'Winterspiele', 'Juegos de invierno', 'Giochi invernali', 'Lojërat e dimrit', 'Os jogos de inverno', 'Vinterspelen', 'Vinterlegene', '冬季競技', '冬季运动会', '겨울 게임', 'Зимние игры', 'الألعاب الشتوية', 'Jocuri de iarnă'),
 ('Lights', 'Lights', 'Lights', 'Lights', 'Lights', 'Lights', 'Lights', 'Lights', 'Lights', 'Lights', 'Lights', 'Lights', 'Огоньки', 'الأضواء', 'Lights'),
 ('Liste des fenêtres', 'Window List', 'Fensterliste', 'Lista de ventanas', 'Elenco finestre', 'Lista e dritareve', 'Lista de janelas', 'Fönsterlista', 'Vinduesliste', 'ウィンドウ・リスト', '窗口列表', '창 목록', 'Список окон', 'قائمة النوافذ', 'Listă ferestre'),
 ('Liste des fenêtres :', 'Window list:', 'Fensterliste:', 'Lista de ventanas:', 'Elenco finestre:', 'Lista e dritareve:', 'Lista de janelas:', 'Fönsterlista:', 'Vinduesliste:', 'ウィンドウ・リスト:', '窗口列表:', '창 목록:', 'Список окон:', 'قائمة النوافذ:', 'Listă ferestre:'),
 ('Logo', 'Logo', 'Logo', 'Logo', 'Logo', 'Logoja', 'Logótipo', 'Logotyp', 'Logo', 'ロゴ', '徽标', '로고', 'Логотип', 'الشعار', 'Logo'),
 ('Logo affiché au démarrage du bureau :', 'Logo shown at desktop startup:', 'Logo beim Start des Desktops:', 'Logo al iniciar el escritorio:', "Logo all'avvio della scrivania:", 'Logoja në nisjen e desktopit:', 'Logótipo ao iniciar o ambiente:', 'Logotyp vid start av skrivbordet:', 'Logo ved start af skrivebordet:', 'デスクトップ起動時に表示するロゴ:', '桌面启动时显示的徽标:', '바탕 화면 시작 시 표시할 로고:', 'Логотип при запуске рабочего стола:', 'الشعار عند بدء سطح المكتب:', 'Logo afișat la pornirea desktopului:'),
 ('Loisirs', 'Leisure', 'Freizeit', 'Ocio', 'Tempo libero', 'Kohë e lirë', 'Lazer', 'Fritid', 'Fritid', '趣味', '休闲', '여가', 'Досуг', 'التسلية', 'Timp liber'),
 ('Longue', 'Long', 'Lang', 'Larga', 'Lunga', 'E gjatë', 'Longa', 'Lång', 'Lang', '長い', '长', '길게', 'Длинный', 'طويل', 'Lungă'),
 ('Longueur de la traînée', 'Trail length', 'Spurlänge', 'Longitud del rastro', 'Lunghezza della scia', 'Gjatësia e gjurmës', 'Comprimento do rasto', 'Spårets längd', 'Sporets længde', '軌跡の長さ', '轨迹长度', '자취 길이', 'Длина следа', 'طول الأثر', 'Lungimea urmei'),
 ('Lorenzo', 'Lorenzo', 'Lorenzo', 'Lorenzo', 'Lorenzo', 'Lorenzo', 'Lorenzo', 'Lorenzo', 'Lorenzo', 'Lorenzo', 'Lorenzo', 'Lorenzo', 'Lorenzo', 'Lorenzo', 'Lorenzo'),
 ('Zeroxder', 'Zeroxder', 'Zeroxder', 'Zeroxder', 'Zeroxder', 'Zeroxder', 'Zeroxder', 'Zeroxder', 'Zeroxder', 'Zeroxder', 'Zeroxder', 'Zeroxder', 'Zeroxder', 'Zeroxder', 'Zeroxder'),
 ('Magenta', 'Magenta', 'Magenta', 'Magenta', 'Magenta', 'Magenta', 'Magenta', 'Magenta', 'Magenta', 'マゼンタ', '洋红色', '자홍', 'Пурпурный', 'أرجواني', 'Magenta'),
 ('Magenta foncé', 'Dark Magenta', 'Dunkelmagenta', 'Magenta oscuro', 'Magenta scuro', 'Magenta e errët', 'Magenta escuro', 'Mörk magenta', 'Mørk magenta', '濃いマゼンタ', '深洋红色', '진한 자홍', 'Темно-пурпурный', 'أرجواني داكن', 'Magenta închis'),
 ('Mahjongg Solitaire', 'Mahjongg Solitaire', 'Mahjongg-Solitär', 'Solitario Mahjongg', 'Solitario Mahjongg', 'Mahjongg Solitar', 'Mahjongg Solitário', 'Mahjongg-patiens', 'Mahjongg-kabale', '麻雀ソリティア', '麻将接龙', '마작 솔리테어', 'Пасьянс Маджонг', 'سوليتير ماجونغ', 'Mahjongg Solitaire'),
 ('Maj + clic du bouton 1', 'Shift + button 1 click', 'Umschalt + Klick mit Taste 1', 'Mayús + clic del botón 1', 'Maiusc + clic del pulsante 1', 'Shift + klikim i butonit 1', 'Shift + clique do botão 1', 'Skift + klick med knapp 1', 'Skift + klik med knap 1', 'Shift + ボタン 1 のクリック', 'Shift + 单击按钮 1', 'Shift + 버튼 1 클릭', 'Shift + щелчок кнопкой 1', 'Shift + نقر الزر 1', 'Shift + clic pe butonul 1'),
 ('Manette de jeu', 'Joystick', 'Joystick', 'Mando de juego', 'Joystick', 'Levë loje', 'Joystick', 'Styrspak', 'Joystick', 'ゲームパッド', '游戏手柄', '게임패드', 'Джойстик', 'ذراع التحكم', 'Joystick'),
 ('Mariage', 'Wedding', 'Hochzeit', 'Boda', 'Matrimonio', 'Dasma', 'Casamento', 'Bröllop', 'Bryllup', '結婚式', '婚礼', '결혼식', 'Свадьба', 'الزفاف', 'Nuntă'),
 ('Math', 'Math', 'Mathe', 'Matemáticas', 'Matematica', 'Matematikë', 'Matemática', 'Matematik', 'Matematik', '数学', '数学', '수학', 'Математика', 'الرياضيات', 'Math'),
 ('Maximilien CRM', 'Maximilien CRM', 'Maximilien CRM', 'Maximilien CRM', 'Maximilien CRM', 'Maximilien CRM', 'Maximilien CRM', 'Maximilien CRM', 'Maximilien CRM', 'Maximilien CRM', 'Maximilien CRM', 'Maximilien CRM', 'Maximilien CRM', 'Maximilien CRM', 'Maximilien CRM'),
 ('Maître des mots', 'Word Master', 'Wortmeister', 'Maestro de palabras', 'Maestro di parole', 'Mjeshtri i fjalëve', 'Mestre das palavras', 'Ordmästaren', 'Ordmesteren', '言葉の達人', '文字大师', '단어의 달인', 'Мастер слов', 'سيد الكلمات', 'Maestrul cuvintelor'),
 ('Maître du code', 'Code Master', 'Codemeister', 'Maestro del código', 'Maestro del codice', 'Mjeshtri i kodit', 'Mestre do código', 'Kodmästaren', 'Kodemesteren', 'コードの達人', '密码大师', '코드의 달인', 'Мастер кода', 'سيد الشفرة', 'Maestrul codului'),
 ('Menus contextuels :', 'Context menus:', 'Kontextmenüs:', 'Menús contextuales:', 'Menu contestuali:', 'Menutë e kontekstit:', 'Menus de contexto:', 'Snabbmenyer:', 'Genvejsmenuer:', 'コンテキスト・メニュー:', '快捷菜单:', '상황에 맞는 메뉴:', 'Контекстные меню:', 'القوائم المنبثقة:', 'Meniuri contextuale:'),
 ('Messagerie Telegram', 'Telegram Messenger', 'Telegram-Messenger', 'Mensajería Telegram', 'Messaggistica Telegram', 'Mesazhe Telegram', 'Mensagens Telegram', 'Telegram-meddelanden', 'Telegram-beskeder', 'Telegram メッセンジャー', 'Telegram 消息', 'Telegram 메신저', 'Мессенджер Telegram', 'مراسلة Telegram', 'Mesagerie Telegram'),
 ('Mesures', 'Measurements', 'Maßeinheiten', 'Medidas', 'Misure', 'Masat', 'Medidas', 'Måttenheter', 'Måleenheder', '単位系', '度量单位', '측정 단위', 'Единицы измерения', 'القياسات', 'Măsurători'),
 ('Métrique', 'Metric', 'Metrisch', 'Métricas', 'Metriche', 'Metrike', 'Métricas', 'Metriska', 'Metriske', 'メートル法', '公制', '미터법', 'Метрические', 'المترية', 'Metric'),
 ('Mille-pattes', 'Centipede', 'Tausendfüßler', 'Ciempiés', 'Millepiedi', 'Shumëkëmbëshi', 'Centopeia', 'Tusenfoting', 'Tusindben', 'ムカデ', '蜈蚣', '지네', 'Сороконожка', 'أم أربع وأربعين', 'Miriapodul'),
 ('Minutage', 'Timing', 'Zeitsteuerung', 'Tiempos', 'Tempi', 'Koha', 'Tempos', 'Tidsinställning', 'Timing', 'タイミング', '计时', '타이밍', 'Интервалы', 'التوقيت', 'Timpi'),
 ('Modula-2 Developer', 'Modula-2 Developer', 'Modula-2 Developer', 'Modula-2 Developer', 'Modula-2 Developer', 'Modula-2 Developer', 'Modula-2 Developer', 'Modula-2 Developer', 'Modula-2 Developer', 'Modula-2 Developer', 'Modula-2 Developer', 'Modula-2 Developer', 'Modula-2 Developer', 'Modula-2 Developer', 'Modula-2 Developer'),
 ('Modèles', 'Templates', 'Schablonen', 'Plantillas', 'Modelli', 'Shabllonet', 'Modelos', 'Mallar', 'Skabeloner', 'テンプレート', '模板', '템플릿', 'Шаблоны', 'القوالب', 'Șabloane'),
 ('Mois, jour, année (MM/JJ/AAAA)', 'Month, day, year (MM/DD/YYYY)', 'Monat, Tag, Jahr (MM/TT/JJJJ)', 'Mes, día, año (MM/DD/AAAA)', 'Mese, giorno, anno (MM/GG/AAAA)', 'Muaji, dita, viti (MM/DD/VVVV)', 'Mês, dia, ano (MM/DD/AAAA)', 'Månad, dag, år (MM/DD/ÅÅÅÅ)', 'Måned, dag, år (MM/DD/ÅÅÅÅ)', '月、日、年 (MM/DD/YYYY)', '月、日、年 (MM/DD/YYYY)', '월, 일, 연 (MM/DD/YYYY)', 'Месяц, день, год (ММ/ДД/ГГГГ)', 'شهر، يوم، سنة (MM/DD/YYYY)', 'Lună, zi, an (LL/ZZ/AAAA)'),
 ('Mon Zoo', 'My Zoo', 'Mein Zoo', 'Mi zoo', 'Il mio zoo', 'Zoo-ja ime', 'O meu zoo', 'Mitt zoo', 'Min zoo', 'マイ動物園', '我的动物园', '나의 동물원', 'Мой зоопарк', 'حديقة حيواناتي', 'Zoo-ul meu'),
 ('Multimédia', 'Multimedia', 'Multimedia', 'Multimedia', 'Multimedia', 'Multimedia', 'Multimédia', 'Multimedia', 'Multimedie', 'マルチメディア', '多媒体', '멀티미디어', 'Мультимедиа', 'الوسائط المتعددة', 'Multimedia'),
 ('Navigateur Web', 'Web Browser', 'Webbrowser', 'Navegador web', 'Browser Web', 'Shfletues Web', 'Navegador Web', 'Webbläsare', 'Webbrowser', 'Web ブラウザー', '网页浏览器', '웹 브라우저', 'Веб-браузер', 'متصفح الويب', 'Navigator web'),
 ('News Master', 'News Master', 'News Master', 'News Master', 'News Master', 'News Master', 'News Master', 'News Master', 'News Master', 'News Master', 'News Master', 'News Master', 'News Master', 'News Master', 'News Master'),
 ('Noir', 'Black', 'Schwarz', 'Negro', 'Nero', 'E zezë', 'Preto', 'Svart', 'Sort', '黒', '黑色', '검정', 'Черный', 'أسود', 'Negru'),
 ('Nombres', 'Numbers', 'Zahlen', 'Números', 'Numeri', 'Numrat', 'Números', 'Tal', 'Tal', '数値', '数字', '숫자', 'Числа', 'الأرقام', 'Numere'),
 ('North Commander', 'North Commander', 'North Commander', 'North Commander', 'North Commander', 'North Commander', 'North Commander', 'North Commander', 'North Commander', 'North Commander', 'North Commander', 'North Commander', 'North Commander', 'North Commander', 'North Commander'),
 ('Norvège', 'Norway', 'Norwegen', 'Noruega', 'Norvegia', 'Norvegjia', 'Noruega', 'Norge', 'Norge', 'ノルウェー', '挪威', '노르웨이', 'Норвегия', 'النرويج', 'Norvegia'),
 ('Notator for OS2-Zero', 'Notator for OS2-Zero', 'Notator for OS2-Zero', 'Notator for OS2-Zero', 'Notator for OS2-Zero', 'Notator for OS2-Zero', 'Notator for OS2-Zero', 'Notator for OS2-Zero', 'Notator for OS2-Zero', 'Notator for OS2-Zero', 'Notator for OS2-Zero', 'Notator for OS2-Zero', 'Notator for OS2-Zero', 'Notator for OS2-Zero', 'Notator for OS2-Zero'),
 ('Nouveau', 'New', 'Neu', 'Nuevo', 'Nuovo', 'I ri', 'Novo', 'Ny', 'Ny', '新規', '新建', '새로 만들기', 'Создать', 'جديد', 'Nou'),
 ('OS/2-0', 'OS/2-0', 'OS/2-0', 'OS/2-0', 'OS/2-0', 'OS/2-0', 'OS/2-0', 'OS/2-0', 'OS/2-0', 'OS/2-0', 'OS/2-0', 'OS/2-0', 'OS/2-0', 'OS/2-0', 'OS/2-0'),
 ('OS/2-0  Workplace Shell', 'OS/2-0  Workplace Shell', 'OS/2-0  Workplace Shell', 'OS/2-0  Workplace Shell', 'OS/2-0  Workplace Shell', 'OS/2-0  Workplace Shell', 'OS/2-0  Workplace Shell', 'OS/2-0  Workplace Shell', 'OS/2-0  Workplace Shell', 'OS/2-0  Workplace Shell', 'OS/2-0  Workplace Shell', 'OS/2-0  Workplace Shell', 'OS/2-0  Workplace Shell', 'OS/2-0  Workplace Shell', 'OS/2-0  Workplace Shell'),
 ('OS2-Zero Debugger', 'OS2-Zero Debugger', 'OS2-Zero Debugger', 'OS2-Zero Debugger', 'OS2-Zero Debugger', 'OS2-Zero Debugger', 'OS2-Zero Debugger', 'OS2-Zero Debugger', 'OS2-Zero Debugger', 'OS2-Zero デバッガー', 'OS2-Zero 调试器', 'OS2-Zero 디버거', 'OS2-Zero Debugger', 'OS2-Zero Debugger', 'OS2-Zero Debugger'),
 ('Oberon Developer', 'Oberon Developer', 'Oberon Developer', 'Oberon Developer', 'Oberon Developer', 'Oberon Developer', 'Oberon Developer', 'Oberon Developer', 'Oberon Developer', 'Oberon Developer', 'Oberon Developer', 'Oberon Developer', 'Oberon Developer', 'Oberon Developer', 'Oberon Developer'),
 ('Onirologie', 'Oneirology', 'Oneirologie', 'Onirología', 'Onirologia', 'Onirologji', 'Onirologia', 'Drömtydning', 'Drømmetydning', '夢占い', '解梦', '꿈 해몽', 'Онирология', 'تفسير الأحلام', 'Onirologie'),
 ('OpenVSP', 'OpenVSP', 'OpenVSP', 'OpenVSP', 'OpenVSP', 'OpenVSP', 'OpenVSP', 'OpenVSP', 'OpenVSP', 'OpenVSP', 'OpenVSP', 'OpenVSP', 'OpenVSP', 'OpenVSP', 'OpenVSP'),
 ('Or', 'Gold', 'Gold', 'Oro', 'Oro', 'Ar', 'Ouro', 'Guld', 'Guld', '金', '金牌', '금', 'Золото', 'ذهب', 'Aur'),
 ('Ordinateur verrouillé', 'Computer Locked', 'Computer gesperrt', 'Equipo bloqueado', 'Computer bloccato', 'Kompjuteri i kyçur', 'Computador bloqueado', 'Datorn är låst', 'Computeren er låst', 'コンピューターのロック', '计算机已锁定', '컴퓨터 잠김', 'Компьютер заблокирован', 'الحاسوب مقفل', 'Computer blocat'),
 ('Ordre de la date :', 'Date order:', 'Datumsreihenfolge:', 'Orden de la fecha:', 'Ordine della data:', 'Rendi i datës:', 'Ordem da data:', 'Datumordning:', 'Datorækkefølge:', '日付の順序:', '日期顺序:', '날짜 순서:', 'Порядок даты:', 'ترتيب التاريخ:', 'Ordinea datei:'),
 ('Othello', 'Othello', 'Othello', 'Othello', 'Othello', 'Othello', 'Othello', 'Othello', 'Othello', 'リバーシ', '黑白棋', '리버시', 'Отелло', 'أوثيلو', 'Othello'),
 ('Outil de migration', 'Migration Tool', 'Migrationstool', 'Herramienta de migración', 'Strumento di migrazione', 'Mjet migrimi', 'Ferramenta de migração', 'Migreringsverktyg', 'Migreringsværktøj', '移行ツール', '迁移工具', '마이그레이션 도구', 'Средство миграции', 'أداة الترحيل', 'Utilitar de migrare'),
 ('Outils IA', 'AI Tools', 'KI-Tools', 'Herramientas IA', 'Strumenti IA', 'Mjete IA', 'Ferramentas IA', 'AI-verktyg', 'AI-værktøjer', 'AI ツール', 'AI 工具', 'AI 도구', 'Средства ИИ', 'أدوات الذكاء الاصطناعي', 'Unelte IA'),
 ('Outils réseau', 'Network Tools', 'Netzwerk-Tools', 'Herramientas de red', 'Strumenti di rete', 'Mjete rrjeti', 'Ferramentas de rede', 'Nätverksverktyg', 'Netværksværktøjer', 'ネットワーク・ツール', '网络工具', '네트워크 도구', 'Сетевые средства', 'أدوات الشبكة', 'Unelte de rețea'),
 ('Outlink', 'Outlink', 'Outlink', 'Outlink', 'Outlink', 'Outlink', 'Outlink', 'Outlink', 'Outlink', 'Outlink', 'Outlink', 'Outlink', 'Outlink', 'Outlink', 'Outlink'),
 ('Ouvert en tant que : Utilisateur', 'Logged on as: User', 'Angemeldet als: Benutzer', 'Sesión iniciada como: Usuario', 'Connesso come: Utente', 'Hapur si: Përdorues', 'Aberto como: Utilizador', 'Öppnad som: Användare', 'Åbnet som: Bruger', 'ログオン名: ユーザー', '登录身份: 用户', '로그온 계정: 사용자', 'Вход выполнен как: Пользователь', 'مسجل الدخول باسم: المستخدم', 'Conectat ca: Utilizator'),
 ("Ouverture d'un objet déjà ouvert :", 'Opening an object already open:', 'Öffnen eines bereits offenen Objekts:', 'Al abrir un objeto ya abierto:', 'Apertura di un oggetto già aperto:', 'Hapja e objektit tashmë të hapur:', 'Abrir um objeto já aberto:', 'Öppna ett redan öppet objekt:', 'Åbning af allerede åbent objekt:', '既に開いているオブジェクトを開くとき:', '打开已打开的对象时:', '이미 열린 개체를 열 때:', 'Открытие уже открытого объекта:', 'فتح كائن مفتوح بالفعل:', 'Deschiderea unui obiect deja deschis:'),
 ("Ouvrir dans l'~Explorateur", 'Open in ~Explorer', 'Im ~Explorer öffnen', 'Abrir en el ~Explorador', 'Apri in ~Esploratore', 'Hap në ~Eksplorues', 'Abrir no ~Explorador', 'Öppna i ~Utforskaren', 'Åbn i ~Stifinder', 'エクスプローラーで開く(~E)', '在资源管理器中打开(~E)', '탐색기에서 열기(~E)', 'Открыть в ~Проводнике', 'فتح في المستكشف(~E)', 'Deschide în ~Explorator'),
 ('PMREXX', 'PMREXX', 'PMREXX', 'PMREXX', 'PMREXX', 'PMREXX', 'PMREXX', 'PMREXX', 'PMREXX', 'PMREXX', 'PMREXX', 'PMREXX', 'PMREXX', 'PMREXX', 'PMREXX'),
 ('Paint', 'Paint', 'Paint', 'Paint', 'Paint', 'Paint', 'Paint', 'Paint', 'Paint', 'ペイント', '画图', '그림판', 'Paint', 'Paint', 'Paint'),
 ('Par défaut', 'Default', 'Standard', 'Predeterminado', 'Predefinito', 'Parazgjedhje', 'Predefinição', 'Standard', 'Standard', '既定値', '默认', '기본값', 'По умолчанию', 'افتراضي', 'Implicit'),
 ('Par ordre ~alphabetique', '~Alphabetical order', '~Alphabetisch', 'Por orden ~alfabético', 'Ordine ~alfabetico', 'Sipas rendit ~alfabetik', 'Por ordem ~alfabética', 'I ~alfabetisk ordning', 'I ~alfabetisk rækkefølge', '名前順(~A)', '按字母顺序(~A)', '이름순(~A)', 'По ~алфавиту', 'أبجديا(~A)', 'Ordine ~alfabetică'),
 ('Par ~catégorie', 'By ~category', 'Nach ~Kategorie', 'Por ~categoría', 'Per ~categoria', 'Sipas ~kategorisë', 'Por ~categoria', 'Efter ~kategori', 'Efter ~kategori', 'カテゴリー順(~C)', '按类别(~C)', '범주별(~C)', 'По ~категориям', 'حسب الفئة(~C)', 'După ~categorie'),
 ('Partitionnement des disques', 'Disk Partitioning', 'Festplattenpartitionierung', 'Particionado de discos', 'Partizionamento dischi', 'Ndarja e disqeve', 'Particionamento de discos', 'Diskpartitionering', 'Diskpartitionering', 'ディスクのパーティション', '磁盘分区', '디스크 파티션', 'Разбиение дисков', 'تقسيم الأقراص', 'Partiționare discuri'),
 ('Pas de souris.', 'No mouse.', 'Keine Maus.', 'Sin ratón.', 'Nessun mouse.', 'Pa mi.', 'Sem rato.', 'Ingen mus.', 'Ingen mus.', 'マウスがありません。', '没有鼠标。', '마우스가 없습니다.', 'Мышь отсутствует.', 'لا توجد فأرة.', 'Fără mouse.'),
 ('Pascal Developer', 'Pascal Developer', 'Pascal Developer', 'Pascal Developer', 'Pascal Developer', 'Pascal Developer', 'Pascal Developer', 'Pascal Developer', 'Pascal Developer', 'Pascal Developer', 'Pascal Developer', 'Pascal Developer', 'Pascal Developer', 'Pascal Developer', 'Pascal Developer'),
 ('Pascal/4 Developer', 'Pascal/4 Developer', 'Pascal/4 Developer', 'Pascal/4 Developer', 'Pascal/4 Developer', 'Pascal/4 Developer', 'Pascal/4 Developer', 'Pascal/4 Developer', 'Pascal/4 Developer', 'Pascal/4 Developer', 'Pascal/4 Developer', 'Pascal/4 Developer', 'Pascal/4 Developer', 'Pascal/4 Developer', 'Pascal/4 Developer'),
 ('PascalFlow', 'PascalFlow', 'PascalFlow', 'PascalFlow', 'PascalFlow', 'PascalFlow', 'PascalFlow', 'PascalFlow', 'PascalFlow', 'PascalFlow', 'PascalFlow', 'PascalFlow', 'PascalFlow', 'PascalFlow', 'PascalFlow'),
 ('Patience', 'Patience', 'Patience', 'Paciencia', 'Pazienza', 'Pasiens', 'Paciência', 'Patience', 'Patience', 'ペイシェンス', '耐心纸牌', '페이션스', 'Пасьянс', 'الصبر', 'Pasiență'),
 ('Pays', 'Country', 'Land', 'País', 'Paese', 'Vendi', 'País', 'Land', 'Land', '国', '国家', '국가', 'Страна', 'البلد', 'Țară'),
 ("Pays : codes et formats du pays (ligne COUNTRY= de CONFIG.SYS). Heure, Date, Nombres : formats utilisés par les programmes de Presentation Manager (OS2.INI, PM_National). Annuler : valeurs à l'ouverture du carnet ; Par défaut : valeurs du pays.", 'Country: country codes and formats (COUNTRY= line in CONFIG.SYS). Time, Date, Numbers: formats used by Presentation Manager programs (OS2.INI, PM_National). Cancel: values when the notebook was opened; Default: country values.', 'Land: Codes und Formate des Landes (Zeile COUNTRY= in CONFIG.SYS). Uhrzeit, Datum, Zahlen: Formate der Presentation-Manager-Programme (OS2.INI, PM_National). Abbrechen: Werte beim Öffnen; Standard: Werte des Landes.', 'País: códigos y formatos del país (línea COUNTRY= de CONFIG.SYS). Hora, Fecha, Números: formatos de los programas de Presentation Manager (OS2.INI, PM_National). Cancelar: valores al abrir; Predeterminado: valores del país.', "Paese: codici e formati del paese (riga COUNTRY= di CONFIG.SYS). Ora, Data, Numeri: formati dei programmi di Presentation Manager (OS2.INI, PM_National). Annulla: valori all'apertura; Predefinito: valori del paese.", 'Vendi: kodet dhe formatet e vendit (rreshti COUNTRY= i CONFIG.SYS). Ora, Data, Numrat: formatet e programeve të Presentation Manager (OS2.INI, PM_National). Anulo: vlerat në hapje; Parazgjedhje: vlerat e vendit.', 'País: códigos e formatos do país (linha COUNTRY= do CONFIG.SYS). Hora, Data, Números: formatos usados pelos programas do Presentation Manager (OS2.INI, PM_National). Cancelar: valores ao abrir; Predefinição: valores do país.', 'Land: landets koder och format (raden COUNTRY= i CONFIG.SYS). Tid, Datum, Tal: format som används av Presentation Manager-program (OS2.INI, PM_National). Avbryt: värden vid öppning; Standard: landets värden.', 'Land: landets koder og formater (linjen COUNTRY= i CONFIG.SYS). Klokkeslæt, Dato, Tal: formater brugt af Presentation Manager-programmer (OS2.INI, PM_National). Annuller: værdier ved åbning; Standard: landets værdier.', '国: 国のコードと形式 (CONFIG.SYS の COUNTRY= 行)。時刻、日付、数値: Presentation Manager のプログラムの形式 (OS2.INI、PM_National)。キャンセル: ノートを開いた時の値。既定値: 国の値。', '国家: 国家代码和格式 (CONFIG.SYS 的 COUNTRY= 行)。时间、日期、数字: Presentation Manager 程序使用的格式 (OS2.INI、PM_National)。取消: 打开笔记本时的值；默认: 国家的值。', '국가: 국가 코드와 형식(CONFIG.SYS의 COUNTRY= 줄). 시간, 날짜, 숫자: Presentation Manager 프로그램의 형식(OS2.INI, PM_National). 취소: 노트북을 열 때의 값, 기본값: 국가의 값.', 'Страна: коды и форматы страны (строка COUNTRY= в CONFIG.SYS). Время, Дата, Числа: форматы программ Presentation Manager (OS2.INI, PM_National). Отмена: значения при открытии блокнота; По умолчанию: значения страны.', 'البلد: رموز البلد وتنسيقاته (السطر COUNTRY= في CONFIG.SYS). الوقت والتاريخ والأرقام: تنسيقات برامج Presentation Manager (OS2.INI، PM_National). إلغاء: القيم عند فتح الدفتر، افتراضي: قيم البلد.', 'Țară: codurile și formatele țării (linia COUNTRY= din CONFIG.SYS). Oră, Dată, Numere: formate folosite de programele Presentation Manager (OS2.INI, PM_National). Anulare: valorile de la deschiderea carnetului; Implicit: valorile țării.'),
 ('Pays-Bas', 'Netherlands', 'Niederlande', 'Países Bajos', 'Paesi Bassi', 'Holanda', 'Países Baixos', 'Nederländerna', 'Nederlandene', 'オランダ', '荷兰', '네덜란드', 'Нидерланды', 'هولندا', 'Țările de Jos'),
 ('PhotoEditor', 'PhotoEditor', 'PhotoEditor', 'PhotoEditor', 'PhotoEditor', 'PhotoEditor', 'PhotoEditor', 'PhotoEditor', 'PhotoEditor', 'PhotoEditor', 'PhotoEditor', 'PhotoEditor', 'PhotoEditor', 'PhotoEditor', 'PhotoEditor'),
 ('Pointeur comète (traînée du pointeur)', 'Comet cursor (pointer trail)', 'Kometenzeiger (Zeigerspur)', 'Puntero cometa (rastro del puntero)', 'Puntatore cometa (scia del puntatore)', 'Tregues kometë (gjurma e treguesit)', 'Ponteiro cometa (rasto do ponteiro)', 'Kometpekare (pekarspår)', 'Kometmarkør (markørspor)', '彗星ポインター (ポインターの軌跡)', '彗星指针 (指针轨迹)', '혜성 포인터(포인터 자취)', 'Указатель-комета (след указателя)', 'مؤشر المذنب (أثر المؤشر)', 'Indicator cometă (urma indicatorului)'),
 ('Pointeurs', 'Pointers', 'Zeiger', 'Punteros', 'Puntatori', 'Treguesit', 'Ponteiros', 'Pekare', 'Markører', 'ポインター', '指针', '포인터', 'Указатели', 'المؤشرات', 'Indicatori'),
 ('Poker', 'Poker', 'Poker', 'Póquer', 'Poker', 'Poker', 'Póquer', 'Poker', 'Poker', 'ポーカー', '扑克', '포커', 'Покер', 'البوكر', 'Poker'),
 ('Portugal', 'Portugal', 'Portugal', 'Portugal', 'Portogallo', 'Portugalia', 'Portugal', 'Portugal', 'Portugal', 'ポルトガル', '葡萄牙', '포르투갈', 'Португалия', 'البرتغال', 'Portugalia'),
 ('Position du symbole :', 'Symbol position:', 'Symbolposition:', 'Posición del símbolo:', 'Posizione del simbolo:', 'Pozicioni i simbolit:', 'Posição do símbolo:', 'Symbolens placering:', 'Symbolets placering:', '記号の位置:', '符号位置:', '기호 위치:', 'Положение символа:', 'موضع الرمز:', 'Poziția simbolului:'),
 ('PresentPoint', 'PresentPoint', 'PresentPoint', 'PresentPoint', 'PresentPoint', 'PresentPoint', 'PresentPoint', 'PresentPoint', 'PresentPoint', 'PresentPoint', 'PresentPoint', 'PresentPoint', 'PresentPoint', 'PresentPoint', 'PresentPoint'),
 ('Productivité', 'Productivity', 'Produktivität', 'Productividad', 'Produttività', 'Produktiviteti', 'Produtividade', 'Produktivitet', 'Produktivitet', '生産性', '办公', '생산성', 'Продуктивность', 'الإنتاجية', 'Productivitate'),
 ('Propriétés', 'Properties', 'Eigenschaften', 'Propiedades', 'Proprietà', 'Vetitë', 'Propriedades', 'Egenskaper', 'Egenskaber', 'プロパティ', '属性', '속성', 'Свойства', 'خصائص', 'Proprietăți'),
 ('Puissance 4', 'Four in a Row', 'Vier gewinnt', 'Cuatro en raya', 'Forza 4', 'Katër në rresht', 'Quatro em linha', 'Fyra i rad', 'Fire på stribe', '四目並べ', '四子棋', '사목 게임', 'Четыре в ряд', 'أربعة في صف', 'Patru în linie'),
 ('Python 3', 'Python 3', 'Python 3', 'Python 3', 'Python 3', 'Python 3', 'Python 3', 'Python 3', 'Python 3', 'Python 3', 'Python 3', 'Python 3', 'Python 3', 'Python 3', 'Python 3'),
 ('Quand un objet du même nom existe déjà :', 'When an object with the same name exists:', 'Wenn ein gleichnamiges Objekt existiert:', 'Si ya existe un objeto del mismo nombre:', 'Se esiste già un oggetto con lo stesso nome:', 'Kur ekziston një objekt me të njëjtin emër:', 'Quando já existe um objeto com o mesmo nome:', 'När ett objekt med samma namn redan finns:', 'Når et objekt med samme navn findes i forvejen:', '同じ名前のオブジェクトが既にある場合:', '已存在同名对象时:', '같은 이름의 개체가 이미 있을 때:', 'Если объект с таким именем уже есть:', 'عند وجود كائن بنفس الاسم:', 'Când există deja un obiect cu același nume:'),
 ('Quilles', 'Bowling', 'Kegeln', 'Bolos', 'Birilli', 'Birilat', 'Bowling', 'Bowling', 'Bowling', 'ボウリング', '保龄球', '볼링', 'Кегли', 'البولينج', 'Popice'),
 ('Rapide', 'Fast', 'Schnell', 'Rápido', 'Veloce', 'Shpejt', 'Rápido', 'Snabb', 'Hurtig', '速い', '快', '빠르게', 'Быстро', 'سريع', 'Rapid'),
 ('Référence des commandes', 'Command Reference', 'Befehlsreferenz', 'Referencia de comandos', 'Guida ai comandi', 'Referenca e komandave', 'Referência de comandos', 'Kommandoreferens', 'Kommandoreference', 'コマンド・リファレンス', '命令参考', '명령 참조', 'Справочник команд', 'مرجع الأوامر', 'Referința comenzilor'),
 ('Renommer', 'Rename', 'Umbenennen', 'Cambiar nombre', 'Rinomina', 'Riemërto', 'Mudar o nome', 'Byt namn', 'Omdøb', '名前の変更', '重命名', '이름 바꾸기', 'Переименовать', 'إعادة تسمية', 'Redenumire'),
 ("Résolution de l'écran :", 'Screen resolution:', 'Bildschirmauflösung:', 'Resolución de pantalla:', 'Risoluzione dello schermo:', 'Rezolucioni i ekranit:', 'Resolução do ecrã:', 'Skärmupplösning:', 'Skærmopløsning:', '画面の解像度:', '屏幕分辨率:', '화면 해상도:', 'Разрешение экрана:', 'دقة الشاشة:', 'Rezoluția ecranului:'),
 ('Réussi', 'Success', 'Erfolg', 'Correcto', 'Riuscito', 'Me sukses', 'Conseguido', 'Lyckades', 'Lykkedes', '成功', '成功', '성공', 'Успешно', 'نجح', 'Reușit'),
 ('Rouge', 'Red', 'Rot', 'Rojo', 'Rosso', 'E kuqe', 'Vermelho', 'Röd', 'Rød', '赤', '红色', '빨강', 'Красный', 'أحمر', 'Roșu'),
 ('Rouge foncé', 'Dark Red', 'Dunkelrot', 'Rojo oscuro', 'Rosso scuro', 'E kuqe e errët', 'Vermelho escuro', 'Mörkröd', 'Mørkerød', '濃い赤', '深红色', '진한 빨강', 'Темно-красный', 'أحمر داكن', 'Roșu închis'),
 ('Roulette', 'Roulette', 'Roulette', 'Ruleta', 'Roulette', 'Ruleta', 'Roleta', 'Roulette', 'Roulette', 'ルーレット', '轮盘', '룰렛', 'Рулетка', 'الروليت', 'Ruletă'),
 ('Royaume-Uni', 'United Kingdom', 'Großbritannien', 'Reino Unido', 'Regno Unito', 'Mbretëria e Bashkuar', 'Reino Unido', 'Storbritannien', 'Storbritannien', 'イギリス', '英国', '영국', 'Великобритания', 'المملكة المتحدة', 'Regatul Unit'),
 ('Résumé automatique (Sumy)', 'Auto Summary (Sumy)', 'Auto-Zusammenfassung (Sumy)', 'Resumen automático (Sumy)', 'Riassunto automatico (Sumy)', 'Përmbledhje automatike (Sumy)', 'Resumo automático (Sumy)', 'Automatisk sammanfattning (Sumy)', 'Automatisk resumé (Sumy)', '自動要約 (Sumy)', '自动摘要 (Sumy)', '자동 요약 (Sumy)', 'Автореферат (Sumy)', 'تلخيص آلي (Sumy)', 'Rezumat automat (Sumy)'),
 ('SQL Developer', 'SQL Developer', 'SQL Developer', 'SQL Developer', 'SQL Developer', 'SQL Developer', 'SQL Developer', 'SQL Developer', 'SQL Developer', 'SQL Developer', 'SQL Developer', 'SQL Developer', 'SQL Developer', 'SQL Developer', 'SQL Developer'),
 ('Sample Accounting', 'Sample Accounting', 'Sample Accounting', 'Sample Accounting', 'Sample Accounting', 'Sample Accounting', 'Sample Accounting', 'Sample Accounting', 'Sample Accounting', 'Sample Accounting', 'Sample Accounting', 'Sample Accounting', 'Sample Accounting', 'Sample Accounting', 'Sample Accounting'),
 ('ScanDisk', 'ScanDisk', 'ScanDisk', 'ScanDisk', 'ScanDisk', 'ScanDisk', 'ScanDisk', 'ScanDisk', 'ScanDisk', 'ScanDisk', 'ScanDisk', 'ScanDisk', 'ScanDisk', 'ScanDisk', 'ScanDisk'),
 ('Science', 'Science', 'Wissenschaft', 'Ciencia', 'Scienza', 'Shkenca', 'Ciência', 'Vetenskap', 'Videnskab', '科学', '科学', '과학', 'Наука', 'العلوم', 'Știință'),
 ('Séparateur :', 'Separator:', 'Trennzeichen:', 'Separador:', 'Separatore:', 'Ndarësi:', 'Separador:', 'Avgränsare:', 'Separator:', '区切り記号:', '分隔符:', '구분 기호:', 'Разделитель:', 'الفاصل:', 'Separator:'),
 ('Séparateur de liste :', 'List separator:', 'Listentrennzeichen:', 'Separador de lista:', 'Separatore di elenco:', 'Ndarësi i listës:', 'Separador de listas:', 'Listavgränsare:', 'Listeseparator:', 'リストの区切り記号:', '列表分隔符:', '목록 구분 기호:', 'Разделитель списка:', 'فاصل القائمة:', 'Separator de listă:'),
 ('Séparateur décimal :', 'Decimal separator:', 'Dezimaltrennzeichen:', 'Separador decimal:', 'Separatore decimale:', 'Ndarësi dhjetor:', 'Separador decimal:', 'Decimaltecken:', 'Decimalseparator:', '小数点の記号:', '小数点符号:', '소수점 기호:', 'Десятичный разделитель:', 'الفاصل العشري:', 'Separator zecimal:'),
 ('Séparateur des milliers :', 'Thousands separator:', 'Tausendertrennzeichen:', 'Separador de miles:', 'Separatore delle migliaia:', 'Ndarësi i mijëshëve:', 'Separador de milhares:', 'Tusentalsavgränsare:', 'Tusindtalsseparator:', '桁区切り記号:', '千位分隔符:', '천 단위 구분 기호:', 'Разделитель тысяч:', 'فاصل الآلاف:', 'Separator de mii:'),
 ('Serveur Bureau à distance', 'Remote Desktop Server', 'Remotedesktop-Server', 'Servidor de Escritorio remoto', 'Server Desktop remoto', 'Server i desktopit në distancë', 'Servidor de Ambiente Remoto', 'Fjärrskrivbordsserver', 'Fjernskrivebordsserver', 'リモートデスクトップ・サーバー', '远程桌面服务器', '원격 데스크톱 서버', 'Сервер удаленного рабочего стола', 'خادم سطح المكتب البعيد', 'Server desktop la distanță'),
 ('Serveur SSH', 'SSH Server', 'SSH-Server', 'Servidor SSH', 'Server SSH', 'Server SSH', 'Servidor SSH', 'SSH-server', 'SSH-server', 'SSH サーバー', 'SSH 服务器', 'SSH 서버', 'Сервер SSH', 'خادم SSH', 'Server SSH'),
 ('Serveur Web', 'Web Server', 'Webserver', 'Servidor web', 'Server Web', 'Server Web', 'Servidor Web', 'Webbserver', 'Webserver', 'Web サーバー', 'Web 服务器', '웹 서버', 'Веб-сервер', 'خادم الويب', 'Server Web'),
 ('Serveur de jeux', 'Game Server', 'Spieleserver', 'Servidor de juegos', 'Server di gioco', 'Server lojërash', 'Servidor de jogos', 'Spelserver', 'Spilserver', 'ゲーム・サーバー', '游戏服务器', '게임 서버', 'Игровой сервер', 'خادم الألعاب', 'Server de jocuri'),
 ('Simulateur de planète', 'Planet Simulator', 'Planetensimulator', 'Simulador de planetas', 'Simulatore di pianeti', 'Simulator planeti', 'Simulador de planeta', 'Planetsimulator', 'Planetsimulator', '惑星シミュレーター', '行星模拟器', '행성 시뮬레이터', 'Симулятор планеты', 'محاكي الكواكب', 'Simulator de planetă'),
 ('Soccer', 'Soccer', 'Fußball', 'Fútbol', 'Calcio', 'Futboll', 'Futebol', 'Fotboll', 'Fodbold', 'サッカー', '足球', '축구', 'Футбол', 'كرة القدم', 'Fotbal'),
 ('Soko-Ban', 'Soko-Ban', 'Soko-Ban', 'Soko-Ban', 'Soko-Ban', 'Soko-Ban', 'Soko-Ban', 'Soko-Ban', 'Soko-Ban', '倉庫番', '推箱子', '소코반', 'Сокобан', 'سوكوبان', 'Soko-Ban'),
 ('SolderRun-BPM', 'SolderRun-BPM', 'SolderRun-BPM', 'SolderRun-BPM', 'SolderRun-BPM', 'SolderRun-BPM', 'SolderRun-BPM', 'SolderRun-BPM', 'SolderRun-BPM', 'SolderRun-BPM', 'SolderRun-BPM', 'SolderRun-BPM', 'SolderRun-BPM', 'SolderRun-BPM', 'SolderRun-BPM'),
 ('Solitaire - Klondike', 'Solitaire - Klondike', 'Solitär - Klondike', 'Solitario - Klondike', 'Solitario - Klondike', 'Solitar - Klondike', 'Solitário - Klondike', 'Patiens - Klondike', 'Kabale - Klondike', 'ソリティア - クロンダイク', '纸牌 - 克朗代克', '솔리테어 - 클론다이크', 'Пасьянс - Клондайк', 'سوليتير - كلوندايك', 'Solitaire - Klondike'),
 ('Soufflerie', 'Wind Tunnel', 'Windkanal', 'Túnel de viento', 'Galleria del vento', 'Tuneli i erës', 'Túnel de vento', 'Vindtunnel', 'Vindtunnel', '風洞', '风洞', '풍동', 'Аэродинамическая труба', 'النفق الهوائي', 'Suflerie'),
 ('Souris - délai du double clic :', 'Mouse - double-click delay:', 'Maus - Doppelklickverzögerung:', 'Ratón - retardo del doble clic:', 'Mouse - ritardo del doppio clic:', 'Miu - vonesa e klikimit të dyfishtë:', 'Rato - intervalo do duplo clique:', 'Mus - dubbelklickshastighet:', 'Mus - dobbeltklikhastighed:', 'マウス - ダブルクリックの間隔:', '鼠标 - 双击间隔:', '마우스 - 두 번 클릭 간격:', 'Мышь - интервал двойного щелчка:', 'الفأرة - مهلة النقر المزدوج:', 'Mouse - întârziere dublu clic:'),
 ('Souris : clic pour choisir, double clic pour ouvrir, bouton 2 pour le menu. Clavier : flèches, Entrée, Maj+F10 (menu), Ctrl+Échap (fenêtres), F5, Suppr, Retour arrière, Alt+F4.', 'Mouse: click to select, double-click to open, button 2 for the menu. Keyboard: arrows, Enter, Shift+F10 (menu), Ctrl+Esc (windows), F5, Del, Backspace, Alt+F4.', 'Maus: Klick zum Auswählen, Doppelklick zum Öffnen, Taste 2 für das Menü. Tastatur: Pfeile, Eingabe, Umschalt+F10 (Menü), Strg+Esc (Fenster), F5, Entf, Rücktaste, Alt+F4.', 'Ratón: clic para elegir, doble clic para abrir, botón 2 para el menú. Teclado: flechas, Intro, Mayús+F10 (menú), Ctrl+Esc (ventanas), F5, Supr, Retroceso, Alt+F4.', 'Mouse: clic per scegliere, doppio clic per aprire, pulsante 2 per il menu. Tastiera: frecce, Invio, Maiusc+F10 (menu), Ctrl+Esc (finestre), F5, Canc, Backspace, Alt+F4.', 'Miu: klikim për të zgjedhur, klikim i dyfishtë për të hapur, butoni 2 për menunë. Tastiera: shigjetat, Enter, Shift+F10 (menu), Ctrl+Esc (dritaret), F5, Delete, Backspace, Alt+F4.', 'Rato: clique para selecionar, duplo clique para abrir, botão 2 para o menu. Teclado: setas, Enter, Shift+F10 (menu), Ctrl+Esc (janelas), F5, Del, Retrocesso, Alt+F4.', 'Mus: klicka för att markera, dubbelklicka för att öppna, knapp 2 för menyn. Tangentbord: pilar, Retur, Skift+F10 (meny), Ctrl+Esc (fönster), F5, Delete, Backsteg, Alt+F4.', 'Mus: klik for at markere, dobbeltklik for at åbne, knap 2 for menuen. Tastatur: piletaster, Enter, Skift+F10 (menu), Ctrl+Esc (vinduer), F5, Delete, Tilbage, Alt+F4.', 'マウス: クリックで選択、ダブルクリックで開く、ボタン 2 でメニュー。キーボード: 矢印、Enter、Shift+F10 (メニュー)、Ctrl+Esc (ウィンドウ)、F5、Del、Backspace、Alt+F4。', '鼠标: 单击选择，双击打开，按钮 2 打开菜单。键盘: 箭头、Enter、Shift+F10 (菜单)、Ctrl+Esc (窗口)、F5、Del、Backspace、Alt+F4。', '마우스: 클릭하면 선택, 두 번 클릭하면 열기, 버튼 2는 메뉴. 키보드: 화살표, Enter, Shift+F10(메뉴), Ctrl+Esc(창), F5, Del, Backspace, Alt+F4.', 'Мышь: щелчок - выбор, двойной щелчок - открытие, кнопка 2 - меню. Клавиатура: стрелки, Enter, Shift+F10 (меню), Ctrl+Esc (окна), F5, Del, Backspace, Alt+F4.', 'الفأرة: نقرة للتحديد، نقرة مزدوجة للفتح، الزر 2 للقائمة. لوحة المفاتيح: الأسهم، Enter، Shift+F10 (القائمة)، Ctrl+Esc (النوافذ)، F5، Del، Backspace، Alt+F4.', 'Mouse: clic pentru selectare, dublu clic pentru deschidere, butonul 2 pentru meniu. Tastatură: săgeți, Enter, Shift+F10 (meniu), Ctrl+Esc (ferestre), F5, Del, Backspace, Alt+F4.'),
 ('Statistiques', 'Statistics', 'Statistik', 'Estadísticas', 'Statistiche', 'Statistika', 'Estatísticas', 'Statistik', 'Statistik', '詳細な', '详细', '상세', 'Статистика', 'الإحصائيات', 'Statistici'),
 ('Statistiques de jeu', 'Game Statistics', 'Spielstatistik', 'Estadísticas de juego', 'Statistiche di gioco', 'Statistikat e lojës', 'Estatísticas de jogo', 'Spelstatistik', 'Spilstatistik', 'ゲーム統計', '游戏统计', '게임 통계', 'Игровая статистика', 'إحصائيات الألعاب', 'Statistici de joc'),
 ('Statistiques de jeu non disponibles (GAMERS.DLL absente)', 'Game statistics not available (GAMERS.DLL missing)', 'Spielstatistik nicht verfügbar (GAMERS.DLL fehlt)', 'Estadísticas de juego no disponibles (falta GAMERS.DLL)', 'Statistiche di gioco non disponibili (GAMERS.DLL assente)', 'Statistikat e lojës nuk ofrohen (mungon GAMERS.DLL)', 'Estatísticas de jogo indisponíveis (falta GAMERS.DLL)', 'Spelstatistik ej tillgänglig (GAMERS.DLL saknas)', 'Spilstatistik ikke tilgængelig (GAMERS.DLL mangler)', 'ゲーム統計は利用できません (GAMERS.DLL がありません)', '游戏统计不可用 (缺少 GAMERS.DLL)', '게임 통계를 사용할 수 없습니다(GAMERS.DLL 없음)', 'Игровая статистика недоступна (нет GAMERS.DLL)', 'إحصائيات الألعاب غير متاحة (GAMERS.DLL مفقود)', 'Statistici de joc indisponibile (lipsește GAMERS.DLL)'),
 ('Statistiques de température', 'Temperature Statistics', 'Temperaturstatistik', 'Estadísticas de temperatura', 'Statistiche della temperatura', 'Statistika të temperaturës', 'Estatísticas de temperatura', 'Temperaturstatistik', 'Temperaturstatistik', '気温統計', '温度统计', '온도 통계', 'Статистика температуры', 'إحصائيات درجة الحرارة', 'Statistici de temperatură'),
 ('StormView', 'StormView', 'StormView', 'StormView', 'StormView', 'StormView', 'StormView', 'StormView', 'StormView', 'StormView', 'StormView', 'StormView', 'StormView', 'StormView', 'StormView'),
 ('Sudoku', 'Sudoku', 'Sudoku', 'Sudoku', 'Sudoku', 'Sudoku', 'Sudoku', 'Sudoku', 'Sudoku', '数独', '数独', '스도쿠', 'Судоку', 'سودوكو', 'Sudoku'),
 ('Suède', 'Sweden', 'Schweden', 'Suecia', 'Svezia', 'Suedia', 'Suécia', 'Sverige', 'Sverige', 'スウェーデン', '瑞典', '스웨덴', 'Швеция', 'السويد', 'Suedia'),
 ('Suisse', 'Switzerland', 'Schweiz', 'Suiza', 'Svizzera', 'Zvicra', 'Suíça', 'Schweiz', 'Schweiz', 'スイス', '瑞士', '스위스', 'Швейцария', 'سويسرا', 'Elveția'),
 ('Supprimer', 'Delete', 'Löschen', 'Eliminar', 'Elimina', 'Fshi', 'Eliminar', 'Ta bort', 'Slet', '削除', '删除', '삭제', 'Удалить', 'حذف', 'Șterge'),
 ('Symbole monétaire :', 'Currency symbol:', 'Währungssymbol:', 'Símbolo de moneda:', 'Simbolo di valuta:', 'Simboli i monedhës:', 'Símbolo monetário:', 'Valutasymbol:', 'Valutasymbol:', '通貨記号:', '货币符号:', '통화 기호:', 'Символ валюты:', 'رمز العملة:', 'Simbol monetar:'),
 ('Système', 'System', 'System', 'Sistema', 'Sistema', 'Sistemi', 'Sistema', 'System', 'System', 'システム', '系统', '시스템', 'Система', 'النظام', 'Sistem'),
 ('Système OS2-Zero', 'OS2-Zero System', 'OS2-Zero-System', 'Sistema OS2-Zero', 'Sistema OS2-Zero', 'Sistemi OS2-Zero', 'Sistema OS2-Zero', 'OS2-Zero System', 'OS2-Zero System', 'OS2-Zero システム', 'OS2-Zero 系统', 'OS2-Zero 시스템', 'Система OS2-Zero', 'نظام OS2-Zero', 'Sistem OS2-Zero'),
 ("Sécurité d'OS/2", 'OS/2 Security', 'OS/2-Sicherheit', 'Seguridad de OS/2', 'Sicurezza di OS/2', 'Siguria e OS/2', 'Segurança do OS/2', 'OS/2-säkerhet', 'OS/2-sikkerhed', 'OS/2 セキュリティー', 'OS/2 安全', 'OS/2 보안', 'Безопасность OS/2', 'أمان OS/2', 'Securitate OS/2'),
 ('TCP/IP', 'TCP/IP', 'TCP/IP', 'TCP/IP', 'TCP/IP', 'TCP/IP', 'TCP/IP', 'TCP/IP', 'TCP/IP', 'TCP/IP', 'TCP/IP', 'TCP/IP', 'TCP/IP', 'TCP/IP', 'TCP/IP'),
 ('Table des éléments', 'Periodic Table', 'Periodensystem', 'Tabla periódica', 'Tavola periodica', 'Tabela periodike', 'Tabela periódica', 'Periodiska systemet', 'Periodiske system', '周期表', '元素周期表', '주기율표', 'Таблица элементов', 'جدول العناصر', 'Tabelul periodic'),
 ('Taille du pointeur :', 'Pointer size:', 'Zeigergröße:', 'Tamaño del puntero:', 'Dimensione del puntatore:', 'Madhësia e treguesit:', 'Tamanho do ponteiro:', 'Pekarstorlek:', 'Markørstørrelse:', 'ポインターのサイズ:', '指针大小:', '포인터 크기:', 'Размер указателя:', 'حجم المؤشر:', 'Mărime indicator:'),
 ('Tampon de traçage', 'Trace Buffer', 'Trace-Puffer', 'Búfer de rastreo', 'Buffer di traccia', 'Buferi i gjurmimit', 'Memória de rastreio', 'Spårningsbuffert', 'Sporingsbuffer', 'トレース・バッファー', '跟踪缓冲区', '추적 버퍼', 'Буфер трассировки', 'مخزن التتبع', 'Tampon de trasare'),
 ('Technologie', 'Technology', 'Technologie', 'Tecnología', 'Tecnologia', 'Teknologjia', 'Tecnologia', 'Teknik', 'Teknologi', 'テクノロジー', '技术', '기술', 'Технологии', 'التكنولوجيا', 'Tehnologie'),
 ('Téléviseur', 'Television', 'Fernseher', 'Televisor', 'Televisore', 'Televizori', 'Televisor', 'TV-apparat', 'Fjernsyn', 'テレビ', '电视机', '텔레비전', 'Телевизор', 'التلفاز', 'Televizor'),
 ('Test de charge', 'Load Test', 'Lasttest', 'Prueba de carga', 'Test di carico', 'Provë ngarkese', 'Teste de carga', 'Belastningstest', 'Belastningstest', '負荷テスト', '负载测试', '부하 테스트', 'Нагрузочный тест', 'اختبار الحمل', 'Test sarcină'),
 ('Test de conduite', 'Driving Test', 'Fahrprüfung', 'Prueba de conducción', 'Esame di guida', 'Provë drejtimi', 'Teste de condução', 'Provkörning', 'Prøvekørsel', '運転テスト', '驾驶测试', '운전 테스트', 'Тест вождения', 'اختبار القيادة', 'Test conducere'),
 ('Tic-Tac-Toe', 'Tic-Tac-Toe', 'Tic-Tac-Toe', 'Tres en raya', 'Tris', 'Tik-Tak-Tok', 'Jogo do galo', 'Tre i rad', 'Kryds og bolle', '三目並べ', '井字棋', '틱택토', 'Крестики-нолики', 'إكس أو', 'Tic-Tac-Toe'),
 ('Tic-Tac-Toe 3D', 'Tic-Tac-Toe 3D', 'Tic-Tac-Toe 3D', 'Tres en raya 3D', 'Tris 3D', 'Tik-Tak-Tok 3D', 'Jogo do galo 3D', 'Tre i rad 3D', 'Kryds og bolle 3D', '三目並べ 3D', '井字棋 3D', '틱택토 3D', 'Крестики-нолики 3D', 'إكس أو 3D', 'Tic-Tac-Toe 3D'),
 ('TileMan', 'TileMan', 'TileMan', 'TileMan', 'TileMan', 'TileMan', 'TileMan', 'TileMan', 'TileMan', 'TileMan', 'TileMan', 'TileMan', 'TileMan', 'TileMan', 'TileMan'),
 ('Titre', 'Title', 'Titel', 'Título', 'Titolo', 'Titulli', 'Título', 'Titel', 'Titel', 'タイトル', '标题', '제목', 'Заголовок', 'العنوان', 'Titlu'),
 ('Titre :', 'Title:', 'Titel:', 'Título:', 'Titolo:', 'Titulli:', 'Título:', 'Titel:', 'Titel:', 'タイトル:', '标题:', '제목:', 'Заголовок:', 'العنوان:', 'Titlu:'),
 ("Titre de l'objet :", 'Object title:', 'Objekttitel:', 'Título del objeto:', "Titolo dell'oggetto:", 'Titulli i objektit:', 'Título do objeto:', 'Objektets titel:', 'Objektets titel:', 'オブジェクトのタイトル:', '对象标题:', '개체 제목:', 'Заголовок объекта:', 'عنوان الكائن:', 'Titlul obiectului:'),
 ('Tours de Hanoï', 'Towers of Hanoi', 'Türme von Hanoi', 'Torres de Hanói', 'Torri di Hanoi', 'Kullat e Hanoit', 'Torres de Hanói', 'Tornen i Hanoi', 'Tårnene i Hanoi', 'ハノイの塔', '汉诺塔', '하노이의 탑', 'Ханойская башня', 'أبراج هانوي', 'Turnurile din Hanoi'),
 ('Traducteur de langue', 'Language Translator', 'Sprachübersetzer', 'Traductor de idiomas', 'Traduttore di lingue', 'Përkthyes gjuhësh', 'Tradutor de idiomas', 'Språköversättare', 'Sprogoversætter', '翻訳ツール', '语言翻译器', '언어 번역기', 'Переводчик', 'مترجم اللغات', 'Traducător de limbi'),
 ('Trappe de souris', 'Mouse Trap', 'Mausefalle', 'Ratonera', 'Trappola per topi', 'Kurthi i miut', 'Ratoeira', 'Råttfällan', 'Musefælden', 'ネズミ捕り', '捕鼠器', '쥐덫', 'Мышеловка', 'مصيدة الفئران', 'Capcană șoareci'),
 ('Trop de fenêtres ouvertes. Fermez-en une.', 'Too many windows open. Close one.', 'Zu viele Fenster geöffnet. Schließen Sie eines.', 'Demasiadas ventanas abiertas. Cierre una.', 'Troppe finestre aperte. Chiuderne una.', 'Shumë dritare të hapura. Mbyllni një.', 'Demasiadas janelas abertas. Feche uma.', 'För många fönster öppna. Stäng ett.', 'For mange vinduer åbne. Luk et.', 'ウィンドウが多すぎます。1 つ閉じてください。', '打开的窗口过多。请关闭一个。', '열린 창이 너무 많습니다. 하나를 닫으십시오.', 'Открыто слишком много окон. Закройте одно.', 'نوافذ مفتوحة كثيرة جدا. أغلق إحداها.', 'Prea multe ferestre deschise. Închideți una.'),
 ('Trop de sessions : fermez un programme.', 'Too many sessions: close a program.', 'Zu viele Sitzungen: Programm schließen.', 'Demasiadas sesiones: cierre un programa.', 'Troppe sessioni: chiudere un programma.', 'Shumë seanca: mbyllni një program.', 'Demasiadas sessões: feche um programa.', 'För många sessioner: stäng ett program.', 'For mange sessioner: luk et program.', 'セッションが多すぎます: プログラムを閉じてください。', '会话过多: 请关闭一个程序。', '세션이 너무 많습니다: 프로그램을 닫으십시오.', 'Слишком много сеансов: закройте программу.', 'جلسات كثيرة جدا: أغلق برنامجا.', 'Prea multe sesiuni: închideți un program.'),
 ('Trophées de', 'Trophies for', 'Trophäen von', 'Trofeos de', 'Trofei di', 'Trofetë e', 'Troféus de', 'Troféer för', 'Trofæer for', 'トロフィー', '奖杯', '트로피', 'Трофеи игрока', 'جوائز اللاعب', 'Trofee pentru'),
 ('Un dossier ne peut pas être déposé dans lui-même.', 'A folder cannot be dropped into itself.', 'Ein Ordner kann nicht in sich selbst abgelegt werden.', 'Una carpeta no se puede soltar en sí misma.', 'Una cartella non può essere rilasciata in se stessa.', 'Një dosje nuk mund të lëshohet brenda vetes.', 'Uma pasta não pode ser largada dentro de si própria.', 'En mapp kan inte släppas i sig själv.', 'En mappe kan ikke slippes i sig selv.', 'フォルダーをそれ自身の中にドロップすることはできません。', '不能将文件夹放到其自身中。', '폴더를 자기 자신 안에 놓을 수 없습니다.', 'Папку нельзя поместить в саму себя.', 'لا يمكن إفلات مجلد داخل نفسه.', 'Un dosar nu poate fi plasat în el însuși.'),
 ('Une unité ne peut être ni déplacée ni copiée ; Ctrl+Maj crée un raccourci.', 'A drive can be neither moved nor copied; Ctrl+Shift creates a shortcut.', 'Ein Laufwerk kann weder verschoben noch kopiert werden; Strg+Umschalt erstellt eine Verknüpfung.', 'Una unidad no se puede mover ni copiar; Ctrl+Mayús crea un acceso directo.', "Un'unità non può essere né spostata né copiata; Ctrl+Maiusc crea un collegamento.", 'Një disk nuk mund të zhvendoset as të kopjohet; Ctrl+Shift krijon një shkurtore.', 'Uma unidade não pode ser movida nem copiada; Ctrl+Shift cria um atalho.', 'En enhet kan varken flyttas eller kopieras; Ctrl+Skift skapar en genväg.', 'Et drev kan hverken flyttes eller kopieres; Ctrl+Skift opretter en genvej.', 'ドライブは移動もコピーもできません。Ctrl+Shift でショートカットを作成します。', '驱动器不能移动或复制；Ctrl+Shift 可创建快捷方式。', '드라이브는 이동하거나 복사할 수 없습니다. Ctrl+Shift로 바로 가기를 만듭니다.', 'Диск нельзя ни переместить, ни скопировать; Ctrl+Shift создает ярлык.', 'لا يمكن نقل محرك أقراص أو نسخه، Ctrl+Shift ينشئ اختصارا.', 'O unitate nu poate fi nici mutată, nici copiată; Ctrl+Shift creează o scurtătură.'),
 ('UniPascal Administration', 'UniPascal Administration', 'UniPascal Administration', 'UniPascal Administration', 'UniPascal Administration', 'UniPascal Administration', 'UniPascal Administration', 'UniPascal Administration', 'UniPascal Administration', 'UniPascal 管理', 'UniPascal 管理', 'UniPascal 관리', 'UniPascal Administration', 'UniPascal Administration', 'UniPascal Administration'),
 ('Urgence', 'Emergency', 'Notfall', 'Emergencia', 'Emergenza', 'Emergjenca', 'Emergência', 'Nödläge', 'Nødsituation', '緊急', '紧急', '긴급', 'Экстренные службы', 'الطوارئ', 'Urgență'),
 ('Utilisez le Gestionnaire des tâches pour fermer une', 'Use the Task Manager to close an', 'Verwenden Sie den Task-Manager, um eine', 'Use el Administrador de tareas para cerrar', 'Usare Gestione attività per chiudere', 'Përdorni Menaxherin e detyrave për të mbyllur', 'Use o Gestor de tarefas para fechar uma', 'Använd Aktivitetshanteraren för att avsluta', 'Brug Joblisten til at lukke et program,', '応答しないアプリケーションを閉じるには', '请使用任务管理器关闭', '응답하지 않는 응용 프로그램을 닫으려면', 'Используйте Диспетчер задач, чтобы закрыть', 'استخدم إدارة المهام لإغلاق', 'Închideți cu Managerul de activități o'),
 ('VCCTL - Ciment et béton', 'VCCTL - Cement and Concrete', 'VCCTL - Zement und Beton', 'VCCTL - Cemento y hormigón', 'VCCTL - Cemento e calcestruzzo', 'VCCTL - Çimento dhe beton', 'VCCTL - Cimento e betão', 'VCCTL - Cement och betong', 'VCCTL - Cement og beton', 'VCCTL - セメントとコンクリート', 'VCCTL - 水泥与混凝土', 'VCCTL - 시멘트와 콘크리트', 'VCCTL - Цемент и бетон', 'VCCTL - الإسمنت والخرسانة', 'VCCTL - Ciment și beton'),
 ("Verrouiller l'ordinateur", 'Lock Computer', 'Computer sperren', 'Bloquear equipo', 'Blocca computer', 'Kyç kompjuterin', 'Bloquear o computador', 'Lås datorn', 'Lås computeren', 'コンピューターのロック', '锁定计算机', '컴퓨터 잠금', 'Заблокировать компьютер', 'قفل الحاسوب', 'Blocare computer'),
 ('Vert', 'Green', 'Grün', 'Verde', 'Verde', 'E gjelbër', 'Verde', 'Grön', 'Grøn', '緑', '绿色', '초록', 'Зеленый', 'أخضر', 'Verde'),
 ('Vert foncé', 'Dark Green', 'Dunkelgrün', 'Verde oscuro', 'Verde scuro', 'Gjelbër e errët', 'Verde escuro', 'Mörkgrön', 'Mørkegrøn', '濃い緑', '深绿色', '진한 초록', 'Темно-зеленый', 'أخضر داكن', 'Verde închis'),
 ('Virtualisation', 'Virtualization', 'Virtualisierung', 'Virtualización', 'Virtualizzazione', 'Virtualizimi', 'Virtualização', 'Virtualisering', 'Virtualisering', '仮想化', '虚拟化', '가상화', 'Виртуализация', 'المحاكاة الافتراضية', 'Virtualizare'),
 ("Visionneuse d'images", 'Image Viewer', 'Bildbetrachter', 'Visor de imágenes', 'Visualizzatore immagini', 'Shikues imazhesh', 'Visualizador de imagens', 'Bildvisare', 'Billedfremviser', '画像ビューアー', '图像查看器', '이미지 뷰어', 'Просмотр изображений', 'عارض الصور', 'Vizor de imagini'),
 ('Visionneuse vidéo', 'Video Viewer', 'Videobetrachter', 'Visor de vídeo', 'Visualizzatore video', 'Shikues videosh', 'Visualizador de vídeo', 'Videovisare', 'Videofremviser', 'ビデオ・ビューアー', '视频查看器', '비디오 뷰어', 'Просмотр видео', 'عارض الفيديو', 'Vizor video'),
 ('Visual Pascal', 'Visual Pascal', 'Visual Pascal', 'Visual Pascal', 'Visual Pascal', 'Visual Pascal', 'Visual Pascal', 'Visual Pascal', 'Visual Pascal', 'Visual Pascal', 'Visual Pascal', 'Visual Pascal', 'Visual Pascal', 'Visual Pascal', 'Visual Pascal'),
 ('Vitesse de déplacement', 'Tracking speed', 'Zeigergeschwindigkeit', 'Velocidad del puntero', 'Velocità del puntatore', 'Shpejtësia e lëvizjes', 'Velocidade de deslocação', 'Rörelsehastighet', 'Bevægelseshastighed', '移動速度', '移动速度', '이동 속도', 'Скорость перемещения', 'سرعة الحركة', 'Viteză de deplasare'),
 ('Vivéo', 'Vivéo', 'Vivéo', 'Vivéo', 'Vivéo', 'Vivéo', 'Vivéo', 'Vivéo', 'Vivéo', 'Viveo', 'Viveo', 'Viveo', 'Viveo', 'Viveo', 'Vivéo'),
 ('Vitrine Studio', 'Vitrine Studio', 'Vitrine Studio', 'Vitrine Studio', 'Vitrine Studio', 'Vitrine Studio', 'Vitrine Studio', 'Vitrine Studio', 'Vitrine Studio', 'Vitrine Studio', 'Vitrine Studio', 'Vitrine Studio', 'Vitrine Studio', 'Vitrine Studio', 'Vitrine Studio'),
 ('Vitrine Studio Code', 'Vitrine Studio Code', 'Vitrine Studio Code', 'Vitrine Studio Code', 'Vitrine Studio Code', 'Vitrine Studio Code', 'Vitrine Studio Code', 'Vitrine Studio Code', 'Vitrine Studio Code', 'Vitrine Studio Code', 'Vitrine Studio Code', 'Vitrine Studio Code', 'Vitrine Studio Code', 'Vitrine Studio Code', 'Vitrine Studio Code'),
 ('Web Developer', 'Web Developer', 'Web Developer', 'Web Developer', 'Web Developer', 'Web Developer', 'Web Developer', 'Web Developer', 'Web Developer', 'Web Developer', 'Web Developer', 'Web Developer', 'Web Developer', 'Web Developer', 'Web Developer'),
 ('WorDium', 'WorDium', 'WorDium', 'WorDium', 'WorDium', 'WorDium', 'WorDium', 'WorDium', 'WorDium', 'WorDium', 'WorDium', 'WorDium', 'WorDium', 'WorDium', 'WorDium'),
 ('Workplace Shell', 'Workplace Shell', 'Workplace Shell', 'Workplace Shell', 'Workplace Shell', 'Workplace Shell', 'Workplace Shell', 'Workplace Shell', 'Workplace Shell', 'Workplace Shell', 'Workplace Shell', 'Workplace Shell', 'Workplace Shell', 'Workplace Shell', 'Workplace Shell'),
 ('Xiangqi', 'Xiangqi', 'Xiangqi', 'Xiangqi', 'Xiangqi', 'Xiangqi', 'Xiangqi', 'Xiangqi', 'Xiangqi', 'シャンチー', '中国象棋', '샹치', 'Сянци', 'شيانغتشي', 'Xiangqi'),
 ('Yahtzee', 'Yahtzee', 'Yahtzee', 'Yahtzee', 'Yahtzee', 'Yahtzee', 'Yahtzee', 'Yahtzee', 'Yahtzee', 'ヤッツィー', '快艇骰子', '야찌', 'Яхтзи', 'ياتزي', 'Yahtzee'),
 ('Zero C# Developer', 'Zero C# Developer', 'Zero C# Developer', 'Zero C# Developer', 'Zero C# Developer', 'Zero C# Developer', 'Zero C# Developer', 'Zero C# Developer', 'Zero C# Developer', 'Zero C# Developer', 'Zero C# Developer', 'Zero C# Developer', 'Zero C# Developer', 'Zero C# Developer', 'Zero C# Developer'),
 ('Zero QBasic', 'Zero QBasic', 'Zero QBasic', 'Zero QBasic', 'Zero QBasic', 'Zero QBasic', 'Zero QBasic', 'Zero QBasic', 'Zero QBasic', 'Zero QBasic', 'Zero QBasic', 'Zero QBasic', 'Zero QBasic', 'Zero QBasic', 'Zero QBasic'),
 ('Zéro avant la virgule (0,5)', 'Leading zero (0.5)', 'Führende Null (0,5)', 'Cero a la izquierda (0,5)', 'Zero iniziale (0,5)', 'Zero para presjes (0,5)', 'Zero antes da vírgula (0,5)', 'Nolla före decimaltecknet (0,5)', 'Nul før kommaet (0,5)', '小数点の前に 0 (0.5)', '小数点前加零 (0.5)', '소수점 앞에 0 표시(0.5)', 'Ноль перед запятой (0,5)', 'صفر قبل الفاصلة (0,5)', 'Zero inițial (0,5)'),
 ('ZeroSMB', 'ZeroSMB', 'ZeroSMB', 'ZeroSMB', 'ZeroSMB', 'ZeroSMB', 'ZeroSMB', 'ZeroSMB', 'ZeroSMB', 'ZeroSMB', 'ZeroSMB', 'ZeroSMB', 'ZeroSMB', 'ZeroSMB', 'ZeroSMB'),
 ('ZeroSpace', 'ZeroSpace', 'ZeroSpace', 'ZeroSpace', 'ZeroSpace', 'ZeroSpace', 'ZeroSpace', 'ZeroSpace', 'ZeroSpace', 'ZeroSpace', 'ZeroSpace', 'ZeroSpace', 'ZeroSpace', 'ZeroSpace', 'ZeroSpace'),
 ('afficher la fenêtre existante', 'show the existing window', 'vorhandenes Fenster anzeigen', 'mostrar la ventana existente', 'mostra la finestra esistente', 'shfaq dritaren ekzistuese', 'mostrar a janela existente', 'visa det befintliga fönstret', 'vis det eksisterende vindue', '既存のウィンドウを表示', '显示现有窗口', '기존 창 표시', 'показать открытое окно', 'عرض النافذة الموجودة', 'afișează fereastra existentă'),
 ('ajouter un numéro au nom', 'add a number to the name', 'Nummer an den Namen anhängen', 'añadir un número al nombre', 'aggiungi un numero al nome', 'shto një numër te emri', 'juntar um número ao nome', 'lägg till ett nummer i namnet', 'føj et nummer til navnet', '名前に番号を付ける', '在名称后添加编号', '이름에 번호 추가', 'добавить номер к имени', 'إضافة رقم إلى الاسم', 'adaugă un număr la nume'),
 ('application qui ne répond pas.', 'application that is not responding.', 'nicht reagierende Anwendung zu beenden.', 'una aplicación que no responde.', "un'applicazione che non risponde.", 'një aplikacion që nuk përgjigjet.', 'aplicação que não responde.', 'ett program som inte svarar.', 'der ikke svarer.', 'タスクマネージャーを使用してください。', '没有响应的应用程序。', '작업 관리자를 사용하십시오.', 'приложение, которое не отвечает.', 'تطبيق لا يستجيب.', 'aplicație care nu răspunde.'),
 ('aucun', 'none', 'keines', 'ninguno', 'nessuno', 'asnjë', 'nenhum', 'inget', 'ingen', 'なし', '无', '없음', 'нет', 'لا شيء', 'niciunul'),
 ("avertir et ne pas créer l'objet", 'warn and do not create the object', 'warnen und Objekt nicht erstellen', 'avisar y no crear el objeto', "avvisa e non creare l'oggetto", 'paralajmëro dhe mos krijo objektin', 'avisar e não criar o objeto', 'varna och skapa inte objektet', 'advar og opret ikke objektet', '警告してオブジェクトを作成しない', '警告且不创建对象', '경고하고 개체를 만들지 않음', 'предупредить и не создавать', 'التحذير وعدم إنشاء الكائن', 'avertizează și nu crea obiectul'),
 ('blanc, bord noir', 'white, black border', 'weiß, schwarzer Rand', 'blanco, borde negro', 'bianco, bordo nero', 'i bardhë, buzë e zezë', 'branco, contorno preto', 'vit, svart kant', 'hvid, sort kant', '白、黒枠', '白色，黑边', '흰색, 검은 테두리', 'белый, черная кайма', 'أبيض، حافة سوداء', 'alb, margine neagră'),
 ('bouton 1 seulement', 'button 1 only', 'nur Taste 1', 'solo botón 1', 'solo pulsante 1', 'vetëm butoni 1', 'só o botão 1', 'endast knapp 1', 'kun knap 1', 'ボタン 1 のみ', '仅按钮 1', '버튼 1만', 'только кнопка 1', 'الزر 1 فقط', 'doar butonul 1'),
 ('bouton 2 (et bouton 1)', 'button 2 (and button 1)', 'Taste 2 (und Taste 1)', 'botón 2 (y botón 1)', 'pulsante 2 (e pulsante 1)', 'butoni 2 (dhe butoni 1)', 'botão 2 (e botão 1)', 'knapp 2 (och knapp 1)', 'knap 2 (og knap 1)', 'ボタン 2 (およびボタン 1)', '按钮 2 (及按钮 1)', '버튼 2(및 버튼 1)', 'кнопка 2 (и кнопка 1)', 'الزر 2 (والزر 1)', 'butonul 2 (și butonul 1)'),
 ('boutons inversés (gaucher)', 'swapped buttons (left-handed)', 'vertauschte Tasten (Linkshänder)', 'botones invertidos (zurdo)', 'pulsanti invertiti (mancino)', 'butonat e këmbyer (mëngjarash)', 'botões invertidos (canhoto)', 'omkastade knappar (vänsterhänt)', 'ombyttede knapper (venstrehåndet)', 'ボタンを入れ替える (左利き)', '交换按钮 (左手)', '버튼 바꾸기(왼손잡이)', 'кнопки поменяны (левша)', 'أزرار معكوسة (أعسر)', 'butoane inversate (stângaci)'),
 ('clic du bouton 2', 'button 2 click', 'Klick mit Taste 2', 'clic del botón 2', 'clic del pulsante 2', 'klikim i butonit 2', 'clique do botão 2', 'klick med knapp 2', 'klik med knap 2', 'ボタン 2 のクリック', '单击按钮 2', '버튼 2 클릭', 'щелчок кнопкой 2', 'نقر الزر 2', 'clic pe butonul 2'),
 ('clic du bouton 3 (milieu)', 'button 3 click (middle)', 'Klick mit Taste 3 (Mitte)', 'clic del botón 3 (central)', 'clic del pulsante 3 (centrale)', 'klikim i butonit 3 (në mes)', 'clique do botão 3 (meio)', 'klick med knapp 3 (mitten)', 'klik med knap 3 (midterste)', 'ボタン 3 (中央) のクリック', '单击按钮 3 (中键)', '버튼 3(가운데) 클릭', 'щелчок кнопкой 3 (средней)', 'نقر الزر 3 (الأوسط)', 'clic pe butonul 3 (mijloc)'),
 ('double clic du bouton 1 sur le bureau', 'button 1 double-click on the desktop', 'Doppelklick mit Taste 1 auf den Desktop', 'doble clic del botón 1 en el escritorio', 'doppio clic del pulsante 1 sulla scrivania', 'klikim i dyfishtë i butonit 1 në desktop', 'duplo clique do botão 1 no ambiente', 'dubbelklick med knapp 1 på skrivbordet', 'dobbeltklik med knap 1 på skrivebordet', 'デスクトップでボタン 1 をダブルクリック', '在桌面上双击按钮 1', '바탕 화면에서 버튼 1 두 번 클릭', 'двойной щелчок кнопкой 1 на столе', 'نقر مزدوج بالزر 1 على سطح المكتب', 'dublu clic cu butonul 1 pe desktop'),
 ('droitier', 'right-handed', 'Rechtshänder', 'diestro', 'destrorso', 'djathtak', 'destro', 'högerhänt', 'højrehåndet', '右利き', '右手', '오른손잡이', 'правша', 'أيمن', 'dreptaci'),
 ('détaillées...', 'in detail...', 'im Detail...', 'detalladas...', 'dettagliate...', 'të detajuara...', 'detalhadas...', 'i detalj...', 'i detaljer...', '統計...', '统计...', '통계...', 'подробно...', 'المفصلة...', 'detaliate...'),
 ('déverrouiller.', 'unlock it.', 'zu entsperren.', 'desbloquearlo.', 'sbloccarlo.', 'zhbllokuar.', 'desbloquear.', 'låsa upp.', 'låse den op.', '押してください。', '解除锁定。', '누르십시오.', 'разблокировать.', 'قفله.', 'deblocați.'),
 ('et a été verrouillé.', 'and has been locked.', 'und wurde gesperrt.', 'y ha sido bloqueado.', 'ed è stato bloccato.', 'dhe është kyçur.', 'e foi bloqueado.', 'och har låsts.', 'og er blevet låst.', 'ロックされています。', '并已被锁定。', '잠겨 있습니다.', 'и заблокирован.', 'وقد تم قفله.', 'și a fost blocat.'),
 ('et sert aux programmes lancés ensuite', 'and is used by programs started later', 'und gilt für danach gestartete Programme', 'y la usan los programas iniciados luego', 'e serve ai programmi avviati in seguito', 'dhe vlen për programet e nisura më pas', 'e serve aos programas iniciados depois', 'och gäller program som startas sedan', 'og bruges af programmer startet senere', '以後に起動するプログラムで使われます', '并用于之后启动的程序', '이후 실행되는 프로그램에 사용됩니다', 'и действует для запускаемых программ', 'ويستخدم للبرامج التي تبدأ لاحقا', 'și este folosită de programele pornite ulterior'),
 ('fréquence verticale en Hz', 'vertical frequency in Hz', 'Vertikalfrequenz in Hz', 'frecuencia vertical en Hz', 'frequenza verticale in Hz', 'frekuenca vertikale në Hz', 'frequência vertical em Hz', 'vertikal frekvens i Hz', 'lodret frekvens i Hz', '垂直周波数 (Hz)', '垂直频率 (Hz)', '수직 주파수(Hz)', 'кадровая частота в Гц', 'التردد العمودي بالهرتز', 'frecvența verticală în Hz'),
 ('gaucher', 'left-handed', 'Linkshänder', 'zurdo', 'mancino', 'mëngjarash', 'canhoto', 'vänsterhänt', 'venstrehåndet', '左利き', '左手', '왼손잡이', 'левша', 'أعسر', 'stângaci'),
 ('grande (32 x 32)', 'large (32 x 32)', 'groß (32 x 32)', 'grande (32 x 32)', 'grande (32 x 32)', 'i madh (32 x 32)', 'grande (32 x 32)', 'stor (32 x 32)', 'stor (32 x 32)', '大 (32 x 32)', '大 (32 x 32)', '크게(32 x 32)', 'большой (32 x 32)', 'كبير (32 x 32)', 'mare (32 x 32)'),
 ("jusqu'à un clic", 'until a click', 'bis zu einem Klick', 'hasta un clic', 'fino a un clic', 'deri në një klikim', 'até um clique', 'tills man klickar', 'indtil et klik', 'クリックするまで', '直到单击', '클릭할 때까지', 'до щелчка', 'حتى النقر', 'până la un clic'),
 ("l'arrêt du système", 'shutting down the system', 'dem Herunterfahren', 'apagar el sistema', 'arrestare il sistema', 'fikjen e sistemit', 'o encerramento do sistema', 'avstängning av systemet', 'nedlukning af systemet', 'システムのシャットダウン', '关闭系统', '시스템 종료', 'завершением работы системы', 'إيقاف تشغيل النظام', 'oprirea sistemului'),
 ("la suppression d'un dossier", 'deleting a folder', 'dem Löschen eines Ordners', 'eliminar una carpeta', 'eliminare una cartella', 'fshirjen e një dosjeje', 'a eliminação de uma pasta', 'borttagning av en mapp', 'sletning af en mappe', 'フォルダーの削除', '删除文件夹', '폴더 삭제', 'удалением папки', 'حذف مجلد', 'ștergerea unui dosar'),
 ("la suppression d'un fichier ou d'un raccourci", 'deleting a file or a shortcut', 'dem Löschen einer Datei/Verknüpfung', 'eliminar un archivo o un acceso directo', 'eliminare un file o un collegamento', 'fshirjen e një skedari ose shkurtoreje', 'a eliminação de um ficheiro ou atalho', 'borttagning av en fil eller genväg', 'sletning af en fil eller genvej', 'ファイルまたはショートカットの削除', '删除文件或快捷方式', '파일 또는 바로 가기 삭제', 'удалением файла или ярлыка', 'حذف ملف أو اختصار', 'ștergerea unui fișier sau scurtături'),
 ('largeur x hauteur x nombre de couleurs', 'width x height x number of colors', 'Breite x Höhe x Anzahl der Farben', 'ancho x alto x número de colores', 'larghezza x altezza x numero di colori', 'gjerësi x lartësi x numër ngjyrash', 'largura x altura x número de cores', 'bredd x höjd x antal färger', 'bredde x højde x antal farver', '幅 x 高さ x 色数', '宽 x 高 x 颜色数', '너비 x 높이 x 색 수', 'ширина x высота x число цветов', 'العرض x الارتفاع x عدد الألوان', 'lățime x înălțime x număr de culori'),
 ('noir, bord blanc', 'black, white border', 'schwarz, weißer Rand', 'negro, borde blanco', 'nero, bordo bianco', 'i zi, buzë e bardhë', 'preto, contorno branco', 'svart, vit kant', 'sort, hvid kant', '黒、白枠', '黑色，白边', '검정, 흰 테두리', 'черный, белая кайма', 'أسود، حافة بيضاء', 'negru, margine albă'),
 ('normale (16 x 16)', 'normal (16 x 16)', 'normal (16 x 16)', 'normal (16 x 16)', 'normale (16 x 16)', 'normal (16 x 16)', 'normal (16 x 16)', 'normal (16 x 16)', 'normal (16 x 16)', '標準 (16 x 16)', '正常 (16 x 16)', '보통(16 x 16)', 'обычный (16 x 16)', 'عادي (16 x 16)', 'normală (16 x 16)'),
 ('ouvrir une nouvelle fenêtre', 'open a new window', 'neues Fenster öffnen', 'abrir una nueva ventana', 'apri una nuova finestra', 'hap një dritare të re', 'abrir uma nova janela', 'öppna ett nytt fönster', 'åbn et nyt vindue', '新しいウィンドウを開く', '打开新窗口', '새 창 열기', 'открыть новое окно', 'فتح نافذة جديدة', 'deschide o fereastră nouă'),
 ('version 0.1', 'version 0.1', 'Version 0.1', 'versión 0.1', 'versione 0.1', 'versioni 0.1', 'versão 0.1', 'version 0.1', 'version 0.1', 'バージョン 0.1', '版本 0.1', '버전 0.1', 'версия 0.1', 'الإصدار 0.1', 'versiunea 0.1'),
 ('~Analyser/Réparer le disque...', '~Analyze/Repair disk...', 'Datenträger ~prüfen/reparieren...', '~Analizar/Reparar disco...', '~Analizza/Ripara disco...', '~Analizo/Riparo diskun...', '~Analisar/Reparar o disco...', '~Analysera/reparera disk...', '~Analysér/reparér disk...', 'ディスクの検査/修復(~K)...', '检查/修复磁盘(~K)...', '디스크 검사/복구(~K)...', 'Проверить/испр~авить диск...', 'فحص/إصلاح القرص(~A)...', '~Analizează/Repară discul...'),
 ('~Dossier', '~Folder', '~Ordner', '~Carpeta', '~Cartella', '~Dosje', '~Pasta', '~Mapp', '~Mappe', 'フォルダー(~F)', '文件夹(~F)', '폴더(~F)', '~Папка', 'مجلد(~F)', '~Dosar'),
 ('~Dossier parent', '~Parent folder', 'Ü~bergeordneter Ordner', 'Carpeta ~superior', 'Cartella ~superiore', '~Dosja mëmë', '~Pasta superior', 'Över~ordnad mapp', '~Overordnet mappe', '親フォルダー(~U)', '上一级文件夹(~U)', '상위 폴더(~U)', '~Родительская папка', 'المجلد الأصل(~P)', 'Dosarul ~părinte'),
 ('~Explorateur OS2-Zero', 'OS2-Zero ~Explorer', 'OS2-Zero-~Explorer', '~Explorador OS2-Zero', '~Esploratore OS2-Zero', '~Eksploruesi OS2-Zero', '~Explorador OS2-Zero', 'OS2-Zero ~Utforskaren', 'OS2-Zero ~Stifinder', 'OS2-Zero エクスプローラー(~E)', 'OS2-Zero 资源管理器(~E)', 'OS2-Zero 탐색기(~E)', '~Проводник OS2-Zero', 'مستكشف OS2-Zero(~E)', '~Exploratorul OS2-Zero'),
 ('~Exporter les statistiques', '~Export statistics', 'Statistik ~exportieren', '~Exportar estadísticas', '~Esporta statistiche', '~Eksporto statistikat', '~Exportar as estatísticas', '~Exportera statistik', '~Eksportér statistik', '統計のエクスポート(~E)', '导出统计(~E)', '통계 내보내기(~E)', '~Экспорт статистики', 'تصدير الإحصائيات(~E)', '~Exportă statisticile'),
 ('~Fermer', '~Close', '~Schließen', 'Ce~rrar', '~Chiudi', '~Mbyll', '~Fechar', '~Stäng', '~Luk', '閉じる(~C)', '关闭(~C)', '닫기(~C)', '~Закрыть', 'إغلاق(~C)', 'În~chide'),
 ('~Fichier de commandes', '~Command file', '~Befehlsdatei', 'Archivo de ~comandos', '~File comandi', 'Skedar ~komandash', '~Ficheiro de comandos', '~Kommandofil', '~Kommandofil', 'コマンドファイル(~C)', '命令文件(~C)', '명령 파일(~C)', '~Командный файл', 'ملف أوامر(~C)', 'Fișier de ~comenzi'),
 ('~Formater le disque...', '~Format disk...', 'Datenträger ~formatieren...', '~Formatear disco...', '~Formatta disco...', '~Formato diskun...', '~Formatar o disco...', '~Formatera disk...', '~Formatér disk...', 'ディスクのフォーマット(~F)...', '格式化磁盘(~F)...', '디스크 포맷(~F)...', '~Форматировать диск...', 'تهيئة القرص(~F)...', '~Formatează discul...'),
 ('~Gestionnaire des tâches', '~Task Manager', '~Task-Manager', 'Administrador de ~tareas', '~Gestione attività', '~Menaxheri i detyrave', '~Gestor de tarefas', '~Aktivitetshanteraren', '~Jobliste', 'タスクマネージャー(~T)', '任务管理器(~T)', '작업 관리자(~T)', '~Диспетчер задач', 'إدارة المهام(~T)', '~Manager activități'),
 ('~Image bitmap', '~Bitmap image', '~Bitmap-Bild', '~Imagen de mapa de bits', '~Immagine bitmap', '~Imazh bitmap', '~Imagem bitmap', '~Bitmappsbild', '~Bitmapbillede', 'ビットマップ画像(~B)', '位图图像(~B)', '비트맵 이미지(~B)', '~Растровое изображение', 'صورة نقطية(~B)', 'Imagine ~bitmap'),
 ('~Importer les statistiques...', '~Import statistics...', 'Statistik ~importieren...', '~Importar estadísticas...', '~Importa statistiche...', '~Importo statistikat...', '~Importar as estatísticas...', '~Importera statistik...', '~Importér statistik...', '統計のインポート(~I)...', '导入统计(~I)...', '통계 가져오기(~I)...', '~Импорт статистики...', 'استيراد الإحصائيات(~I)...', '~Importă statisticile...'),
 ('~Informations système', 'System ~information', 'System~informationen', '~Información del sistema', '~Informazioni di sistema', '~Informacion për sistemin', '~Informações do sistema', '~Systeminformation', '~Systemoplysninger', 'システム情報(~I)', '系统信息(~I)', '시스템 정보(~I)', '~Информация о системе', 'معلومات النظام(~I)', '~Informații sistem'),
 ('~Inverser la sélection', '~Invert selection', 'Auswahl ~umkehren', '~Invertir selección', '~Inverti selezione', '~Përmbys zgjedhjen', '~Inverter a seleção', '~Invertera markering', '~Invertér markering', '選択の反転(~I)', '反向选择(~I)', '선택 영역 반전(~I)', '~Обратить выделение', 'عكس التحديد(~I)', '~Inversează selecția'),
 ('~Invite de commandes ici', 'Command prompt ~here', 'Eingabe~aufforderung hier', '~Indicador de comandos aquí', 'Prompt dei comandi ~qui', '~Rreshti i komandave këtu', '~Linha de comandos aqui', '~Kommandotolk här', 'Kommando~prompt her', 'ここでコマンド・プロンプト(~P)', '在此打开命令提示符(~P)', '여기서 명령 프롬프트(~P)', '~Командная строка здесь', 'موجه الأوامر هنا(~I)', 'Prompt de comandă ~aici'),
 ('~Liste des fenêtres', 'Window ~list', 'Fenster~liste', 'Lista de ~ventanas', '~Elenco finestre', '~Lista e dritareve', '~Lista de janelas', '~Fönsterlista', '~Vinduesliste', 'ウィンドウ・リスト(~W)', '窗口列表(~W)', '창 목록(~W)', 'Список ~окон', 'قائمة النوافذ(~W)', '~Listă ferestre'),
 ('~Modifier (Bloc-notes)', '~Edit (Notepad)', '~Bearbeiten (Editor)', '~Editar (Bloc de notas)', '~Modifica (Blocco note)', '~Redakto (Bllok shënimesh)', '~Editar (Bloco de notas)', '~Redigera (Anteckningar)', '~Rediger (Notesblok)', 'メモ帳で編集(~M)', '用记事本编辑(~M)', '메모장으로 편집(~M)', '~Изменить (Блокнот)', 'تحرير (المفكرة)(~M)', '~Editează (Notepad)'),
 ('~Navigateur Web', '~Web Browser', '~Webbrowser', '~Navegador web', '~Browser Web', '~Shfletues Web', '~Navegador Web', '~Webbläsare', '~Webbrowser', 'Web ブラウザー(~B)', '网页浏览器(~B)', '웹 브라우저(~B)', '~Веб-браузер', 'متصفح الويب(~B)', '~Navigator web'),
 ('~Non trié', '~Unsorted', '~Unsortiert', '~Sin ordenar', '~Non ordinato', '~Pa renditur', '~Não ordenado', '~Osorterad', '~Usorteret', '並べ替えなし(~N)', '不排序(~N)', '정렬 안 함(~N)', '~Без сортировки', 'بدون فرز(~U)', '~Nesortat'),
 ('~Nouveau', '~New', '~Neu', '~Nuevo', '~Nuovo', '~I ri', '~Novo', '~Ny', '~Ny', '新規作成(~N)', '新建(~N)', '새로 만들기(~N)', '~Создать', 'جديد(~N)', '~Nou'),
 ('~Ouvrir', '~Open', 'Ö~ffnen', '~Abrir', '~Apri', '~Hap', '~Abrir', '~Öppna', '~Åbn', '開く(~O)', '打开(~O)', '열기(~O)', '~Открыть', 'فتح(~O)', '~Deschide'),
 ('~Paramètres du système...', 'System ~settings...', 'System~einstellungen...', '~Parámetros del sistema...', '~Parametri di sistema...', '~Cilësimet e sistemit...', '~Definições do sistema...', '~Systeminställningar...', '~Systemindstillinger...', 'システム設定(~P)...', '系统设置(~P)...', '시스템 설정(~P)...', 'Пар~аметры системы...', 'إعدادات النظام(~S)...', '~Setări sistem...'),
 ('~Propriétés', '~Properties', '~Eigenschaften', '~Propiedades', '~Proprietà', '~Vetitë', '~Propriedades', '~Egenskaper', '~Egenskaber', 'プロパティ(~R)', '属性(~R)', '속성(~R)', '~Свойства', 'خصائص(~P)', '~Proprietăți'),
 ('~Réorganiser', '~Arrange', '~Anordnen', '~Reorganizar', '~Riorganizza', '~Rirendit', '~Reorganizar', '~Ordna om', '~Omarranger', '整列(~G)', '重新排列(~G)', '재배열(~G)', '~Упорядочить', 'إعادة الترتيب(~R)', '~Aranjează'),
 ('~Statistiques détaillées...', '~Detailed statistics...', '~Detaillierte Statistik...', 'E~stadísticas detalladas...', '~Statistiche dettagliate...', '~Statistika të detajuara...', '~Estatísticas detalhadas...', '~Detaljerad statistik...', '~Detaljeret statistik...', '詳細な統計(~S)...', '详细统计(~S)...', '상세 통계(~S)...', '~Подробная статистика...', 'إحصائيات مفصلة(~S)...', 'Statistici ~detaliate...'),
 ('~Trier', 'S~ort', '~Sortieren', '~Ordenar', '~Ordina', '~Rendit', '~Ordenar', '~Sortera', '~Sortér', '並べ替え(~O)', '排序(~O)', '정렬(~O)', '~Сортировка', 'فرز(~S)', '~Sortează'),
 ('Paramètres', 'Settings', 'Einstellungen', 'Parámetros', 'Impostazioni', 'Parametrat', 'Parâmetros', 'Inställningar', 'Indstillinger', '設定', '设置', '설정', 'Параметры', 'الإعدادات', 'Setări'),
 ('Page 1 sur 1', 'Page 1 of 1', 'Seite 1 von 1', 'Página 1 de 1', 'Pagina 1 di 1', 'Faqja 1 nga 1', 'Página 1 de 1', 'Sida 1 av 1', 'Side 1 af 1', '1/1 ページ', '第 1 页，共 1 页', '1/1 페이지', 'Страница 1 из 1', 'الصفحة 1 من 1', 'Pagina 1 din 1'),
 ('Le bureau change de langue aussitôt.', 'The desktop changes language at once.', 'Der Desktop wechselt sofort die Sprache.', 'El escritorio cambia de idioma al momento.', 'Il desktop cambia lingua subito.', 'Desktopi ndryshon gjuhë menjëherë.', 'O ambiente muda de idioma de imediato.', 'Skrivbordet byter språk direkt.', 'Skrivebordet skifter sprog med det samme.', 'デスクトップはすぐに切り替わります。', '桌面立即切换语言。', '바탕 화면 언어가 바로 바뀝니다.', 'Рабочий стол сменит язык сразу.', 'تتغير لغة سطح المكتب فورا.', 'Desktopul își schimbă limba imediat.'),
 ('Co~uper', 'Cu~t', '~Ausschneiden', 'Co~rtar', '~Taglia', '~Prit', 'Recor~tar', '~Klipp ut', '~Klip', '切り取り(~T)', '剪切(~T)', '잘라내기(~T)', '~Вырезать', 'قص(~T)', '~Taie'),
 ('~Copier', '~Copy', '~Kopieren', '~Copiar', '~Copia', '~Kopjo', '~Copiar', '~Kopiera', 'K~opier', 'コピー(~C)', '复制(~C)', '복사(~C)', '~Копировать', 'نسخ(~C)', '~Copiază'),
 ('C~oller', '~Paste', '~Einfügen', '~Pegar', '~Incolla', 'N~git', 'C~olar', 'Klistra ~in', '~Indsæt', '貼り付け(~P)', '粘贴(~P)', '붙여넣기(~P)', 'Вст~авить', 'لصق(~P)', '~Lipește'),
 ('Sélectionner ~tout', 'Select ~all', '~Alles auswählen', 'Seleccionar ~todo', 'Seleziona ~tutto', 'Përzgjidh ~të gjitha', 'Selecionar ~tudo', 'Markera ~allt', 'Marker ~alt', 'すべて選択(~A)', '全选(~A)', '모두 선택(~A)', 'Выделить ~все', 'تحديد الكل(~A)', 'Selectează t~otul'),
 ('~Actualiser', '~Refresh', '~Aktualisieren', '~Actualizar', 'A~ggiorna', '~Rifresko', '~Atualizar', '~Uppdatera', '~Opdater', '最新表示(~R)', '刷新(~R)', '새로 고침(~R)', '~Обновить', 'تحديث(~R)', '~Actualizează'),
 ('~Supprimer...', '~Delete...', '~Löschen...', '~Eliminar...', '~Elimina...', '~Fshi...', 'E~xcluir...', '~Ta bort...', '~Slet...', '削除(~D)...', '删除(~D)...', '삭제(~D)...', '~Удалить...', 'حذف(~D)...', 'Ște~rge...'),
 ('Re~nommer...', 'Re~name...', '~Umbenennen...', 'Cambiar ~nombre...', 'Ri~nomina...', 'Ri~emërto...', 'Re~nomear...', 'Byt ~namn...', 'O~mdøb...', '名前の変更(~N)...', '重命名(~N)...', '이름 바꾸기(~N)...', 'Пере~именовать...', 'إعادة تسمية(~N)...', 'Rede~numește...'),
 ('Arrière-plan', 'Background', 'Hintergrund', 'Fondo', 'Sfondo', 'Sfondi', 'Fundo', 'Bakgrund', 'Baggrund', '背景', '背景', '배경', 'Фон', 'الخلفية', 'Fundal'),
 ('Arrière-plan du ~bureau...', 'Desktop ~background...', 'Desktop-~Hintergrund...', 'Fondo del ~escritorio...', 'Sfondo della ~scrivania...', 'Sfondi i ~desktopit...', 'Fundo da ~área de trabalho...', 'Skrivbordets ~bakgrund...', 'Skrivebordets ~baggrund...', 'デスクトップの背景(~B)...', '桌面背景(~B)...', '바탕 화면 배경(~B)...', '~Фон рабочего стола...', 'خلفية سطح المكتب(~B)...', 'Fundalul ~desktopului...'),
 ('Arrière-plan du bureau :', 'Desktop background:', 'Desktop-Hintergrund:', 'Fondo del escritorio:', 'Sfondo della scrivania:', 'Sfondi i desktopit:', 'Fundo da área de trabalho:', 'Skrivbordets bakgrund:', 'Skrivebordets baggrund:', 'デスクトップの背景:', '桌面背景:', '바탕 화면 배경:', 'Фон рабочего стола:', 'خلفية سطح المكتب:', 'Fundalul desktopului:'),
 ('Couleur unie', 'Solid color', 'Einfarbig', 'Color sólido', 'Tinta unita', 'Ngjyrë e plotë', 'Cor sólida', 'Enfärgad', 'Ensfarvet', '単色', '纯色', '단색', 'Сплошной цвет', 'لون خالص', 'Culoare unică'),
 ('Image', 'Image', 'Bild', 'Imagen', 'Immagine', 'Imazh', 'Imagem', 'Bild', 'Billede', 'イメージ', '图像', '이미지', 'Рисунок', 'صورة', 'Imagine'),
 ('Fichier image (.BMP) :', 'Image file (.BMP):', 'Bilddatei (.BMP):', 'Archivo de imagen (.BMP):', 'File immagine (.BMP):', 'Skedari i imazhit (.BMP):', 'Ficheiro de imagem (.BMP):', 'Bildfil (.BMP):', 'Billedfil (.BMP):', 'イメージ ファイル (.BMP):', '图像文件 (.BMP):', '이미지 파일(.BMP):', 'Файл рисунка (.BMP):', 'ملف الصورة (.BMP):', 'Fișier imagine (.BMP):'),
 ("Affichage de l'image :", 'Image display:', 'Bildanzeige:', 'Presentación de la imagen:', "Visualizzazione dell'immagine:", 'Shfaqja e imazhit:', 'Apresentação da imagem:', 'Bildvisning:', 'Billedvisning:', 'イメージの表示:', '图像显示方式:', '이미지 표시:', 'Вид рисунка:', 'عرض الصورة:', 'Afișarea imaginii:'),
 ('Normal (centrée)', 'Normal (centered)', 'Normal (zentriert)', 'Normal (centrada)', 'Normale (centrata)', 'Normal (në qendër)', 'Normal (centrada)', 'Normal (centrerad)', 'Normal (centreret)', '標準 (中央)', '正常 (居中)', '보통(가운데)', 'Обычный (в центре)', 'عادي (في الوسط)', 'Normal (centrată)'),
 ('Mosaïque', 'Tiled', 'Kacheln', 'Mosaico', 'Affiancata', 'Mozaik', 'Mosaico', 'Sida vid sida', 'Fliselagt', '並べて表示', '平铺', '바둑판식', 'Мозаика', 'تجانب', 'Mozaic'),
 ('Étirée', 'Stretched', 'Gestreckt', 'Estirada', 'Estesa', 'E shtrirë', 'Esticada', 'Utsträckt', 'Strakt', '拡大して表示', '拉伸', '늘이기', 'Растянуть', 'تمديد', 'Întinsă'),
 ('Ajustée', 'Scaled to fit', 'Eingepasst', 'Ajustada', 'Adattata', 'E përshtatur', 'Ajustada', 'Anpassad', 'Tilpasset', 'サイズに合わせる', '适应屏幕', '맞춤', 'По размеру', 'احتواء', 'Ajustată'),
 ('Image illisible', 'Unreadable image', 'Bild nicht lesbar', 'Imagen ilegible', 'Immagine illeggibile', 'Imazh i palexueshëm', 'Imagem ilegível', 'Oläsbar bild', 'Ulæseligt billede', '読めないイメージ', '无法读取图像', '읽을 수 없는 이미지', 'Рисунок не читается', 'صورة غير مقروءة', 'Imagine ilizibilă'),
 ('Couleur...', 'Color...', 'Farbe...', 'Color...', 'Colore...', 'Ngjyra...', 'Cor...', 'Färg...', 'Farve...', '色...', '颜色...', '색...', 'Цвет...', 'اللون...', 'Culoare...'),
 ('Clavier', 'Keyboard', 'Tastatur', 'Teclado', 'Tastiera', 'Tastiera', 'Teclado', 'Tangentbord', 'Tastatur', 'キーボード', '键盘', '키보드', 'Клавиатура', 'لوحة المفاتيح', 'Tastatură'),
 ('Disposition', 'Layout', 'Belegung', 'Distribución', 'Layout', 'Paraqitja', 'Esquema', 'Layout', 'Layout', '配列', '布局', '배열', 'Раскладка', 'التخطيط', 'Aranjament'),
 ('Disposition du clavier :', 'Keyboard layout:', 'Tastaturbelegung:', 'Distribución del teclado:', 'Layout della tastiera:', 'Paraqitja e tastierës:', 'Esquema do teclado:', 'Tangentbordslayout:', 'Tastaturlayout:', 'キーボード配列:', '键盘布局:', '키보드 배열:', 'Раскладка клавиатуры:', 'تخطيط لوحة المفاتيح:', 'Aranjament tastatură:'),
 ('Disposition actuelle :', 'Current layout:', 'Aktuelle Belegung:', 'Distribución actual:', 'Layout attuale:', 'Paraqitja aktuale:', 'Esquema atual:', 'Aktuell layout:', 'Aktuelt layout:', '現在の配列:', '当前布局:', '현재 배열:', 'Текущая раскладка:', 'التخطيط الحالي:', 'Aranjament curent:'),
 ('Page de codes :', 'Code page:', 'Codepage:', 'Página de códigos:', 'Tabella codici:', 'Faqja e kodeve:', 'Página de código:', 'Teckentabell:', 'Tegntabel:', 'コードページ:', '代码页:', '코드 페이지:', 'Кодовая страница:', 'صفحة الرموز:', 'Pagina de cod:'),
 ('Bleu : avec Alt Gr', 'Blue: with Alt Gr', 'Blau: mit Alt Gr', 'Azul: con Alt Gr', 'Blu: con Alt Gr', 'Blu: me Alt Gr', 'Azul: com Alt Gr', 'Blå: med Alt Gr', 'Blå: med Alt Gr', '青: Alt Gr と', '蓝色: 配合 Alt Gr', '파랑: Alt Gr과 함께', 'Синий: с Alt Gr', 'أزرق: مع Alt Gr', 'Albastru: cu Alt Gr'),
 ('Rouge : touche morte', 'Red: dead key', 'Rot: Tottaste', 'Rojo: tecla muerta', 'Rosso: tasto morto', 'E kuqe: tast i vdekur', 'Vermelho: tecla morta', 'Röd: död tangent', 'Rød: død tast', '赤: デッドキー', '红色: 死键', '빨강: 데드 키', 'Красный: мёртвая клавиша', 'أحمر: مفتاح ميت', 'Roșu: tastă moartă'),
 ('Changée tout de suite, gardée dans CONFIG.SYS.', 'Changed at once, kept in CONFIG.SYS.', 'Sofort geändert, in CONFIG.SYS gespeichert.', 'Cambiada al instante, guardada en CONFIG.SYS.', 'Cambiato subito, salvato in CONFIG.SYS.', 'Ndryshuar menjëherë, ruajtur në CONFIG.SYS.', 'Alterado já, guardado no CONFIG.SYS.', 'Ändrad direkt, sparad i CONFIG.SYS.', 'Ændret straks, gemt i CONFIG.SYS.', 'すぐに変更し、CONFIG.SYS に保存しました。', '已立即更改并保存在 CONFIG.SYS 中。', '즉시 변경되어 CONFIG.SYS에 저장되었습니다.', 'Изменено сразу, сохранено в CONFIG.SYS.', 'تم التغيير فوراً والحفظ في CONFIG.SYS.', 'Schimbat imediat, păstrat în CONFIG.SYS.'),
 ('Pour cette session seulement (CONFIG.SYS non gardé).', 'For this session only (CONFIG.SYS not kept).', 'Nur für diese Sitzung (CONFIG.SYS nicht gespeichert).', 'Solo para esta sesión (CONFIG.SYS no guardado).', 'Solo per questa sessione (CONFIG.SYS non salvato).', 'Vetëm për këtë seancë (CONFIG.SYS nuk ruhet).', 'Só para esta sessão (CONFIG.SYS não guardado).', 'Bara för denna session (CONFIG.SYS sparas inte).', 'Kun for denne session (CONFIG.SYS gemmes ikke).', 'このセッションのみ (CONFIG.SYS は未保存)。', '仅限本次会话 (未保存 CONFIG.SYS)。', '이번 세션만 해당 (CONFIG.SYS 미저장).', 'Только для этого сеанса (CONFIG.SYS не сохранён).', 'لهذه الجلسة فقط (لم يحفظ CONFIG.SYS).', 'Doar pentru această sesiune (CONFIG.SYS nesalvat).'),
 ('Aide - Clavier', 'Help - Keyboard', 'Hilfe - Tastatur', 'Ayuda - Teclado', 'Aiuto - Tastiera', 'Ndihmë - Tastiera', 'Ajuda - Teclado', 'Hjälp - Tangentbord', 'Hjælp - Tastatur', 'ヘルプ - キーボード', '帮助 - 键盘', '도움말 - 키보드', 'Справка - Клавиатура', 'تعليمات - لوحة المفاتيح', 'Ajutor - Tastatură'),
 ('Disposition : choisie dans la liste, elle est donnée tout de suite au noyau (toutes les sessions) et gardée dans CONFIG.SYS (DEVINFO=KBD). Dessin : Maj en haut, normal en bas, Alt Gr en bleu, touche morte en rouge.', 'Layout: chosen in the list, it is given at once to the kernel (all sessions) and kept in CONFIG.SYS (DEVINFO=KBD). Drawing: Shift at the top, normal at the bottom, Alt Gr in blue, dead key in red.', 'Belegung: in der Liste gewählt, geht sie sofort an den Kernel (alle Sitzungen) und bleibt in CONFIG.SYS (DEVINFO=KBD). Bild: Umschalt oben, normal unten, Alt Gr blau, Tottaste rot.', 'Distribución: elegida en la lista, pasa al instante al núcleo (todas las sesiones) y se guarda en CONFIG.SYS (DEVINFO=KBD). Dibujo: Mayús arriba, normal abajo, Alt Gr en azul, tecla muerta en rojo.', 'Layout: scelto nella lista, passa subito al kernel (tutte le sessioni) e resta in CONFIG.SYS (DEVINFO=KBD). Disegno: Maiusc in alto, normale in basso, Alt Gr in blu, tasto morto in rosso.', 'Paraqitja: e zgjedhur në listë, i jepet menjëherë bërthamës (të gjitha seancat) dhe ruhet në CONFIG.SYS (DEVINFO=KBD). Vizatimi: Shift lart, normal poshtë, Alt Gr blu, tast i vdekur i kuq.', 'Esquema: escolhido na lista, passa já ao núcleo (todas as sessões) e fica no CONFIG.SYS (DEVINFO=KBD). Desenho: Shift em cima, normal em baixo, Alt Gr a azul, tecla morta a vermelho.', 'Layout: vald i listan, ges den direkt till kärnan (alla sessioner) och sparas i CONFIG.SYS (DEVINFO=KBD). Bild: Skift överst, normal nederst, Alt Gr i blått, död tangent i rött.', 'Layout: valgt på listen, gives det straks til kernen (alle sessioner) og gemmes i CONFIG.SYS (DEVINFO=KBD). Tegning: Skift øverst, normal nederst, Alt Gr i blå, død tast i rød.', '配列: 一覧で選ぶとすぐにカーネルへ渡され (全セッション)、CONFIG.SYS (DEVINFO=KBD) に保存されます。図: 上が Shift、下が通常、青が Alt Gr、赤がデッドキー。', '布局: 在列表中选择后立即交给内核 (所有会话) 并保存在 CONFIG.SYS (DEVINFO=KBD) 中。图: 上为 Shift，下为普通，蓝色为 Alt Gr，红色为死键。', '배열: 목록에서 고르면 즉시 커널에 전달되고 (모든 세션) CONFIG.SYS (DEVINFO=KBD)에 저장됩니다. 그림: 위 Shift, 아래 일반, 파랑 Alt Gr, 빨강 데드 키.', 'Раскладка: выбранная в списке, сразу передаётся ядру (все сеансы) и сохраняется в CONFIG.SYS (DEVINFO=KBD). Рисунок: сверху Shift, снизу обычный, синий - Alt Gr, красный - мёртвая клавиша.', 'التخطيط: يُعطى للنواة فور اختياره (كل الجلسات) ويُحفظ في CONFIG.SYS (DEVINFO=KBD). الرسم: Shift أعلى، العادي أسفل، Alt Gr بالأزرق، المفتاح الميت بالأحمر.', 'Aranjament: ales în listă, e dat imediat nucleului (toate sesiunile) și păstrat în CONFIG.SYS (DEVINFO=KBD). Desen: Shift sus, normal jos, Alt Gr albastru, tastă moartă roșu.'),
 ('Délai avant répétition', 'Delay before repeat', 'Verzögerung', 'Retardo de repetición', 'Ritardo di ripetizione', 'Vonesa e përsëritjes', 'Atraso da repetição', 'Fördröjning', 'Forsinkelse', 'リピートまでの時間', '重复延迟', '반복 지연', 'Задержка повтора', 'مهلة التكرار', 'Întârziere repetare'),
 ('Vitesse de répétition', 'Repeat rate', 'Wiederholrate', 'Velocidad de repetición', 'Velocità di ripetizione', 'Shpejtësia e përsëritjes', 'Velocidade de repetição', 'Repetitionshastighet', 'Gentagelseshastighed', 'リピート速度', '重复速度', '반복 속도', 'Скорость повтора', 'سرعة التكرار', 'Viteză repetare'),
 ('Court', 'Short', 'Kurz', 'Corto', 'Breve', 'I shkurtër', 'Curto', 'Kort', 'Kort', '短い', '短', '짧게', 'Короткая', 'قصير', 'Scurtă'),
 ('Long', 'Long', 'Lang', 'Largo', 'Lungo', 'I gjatë', 'Longo', 'Lång', 'Lang', '長い', '长', '길게', 'Длинная', 'طويل', 'Lungă'),
 ('Canada français', 'French Canadian', 'Kanadisch-Französisch', 'Canadiense francés', 'Canadese francese', 'Kanadeze frënge', 'Canadiano francês', 'Kanadensisk franska', 'Fransk-canadisk', 'カナダ (フランス語)', '加拿大法语', '캐나다 프랑스어', 'Канада (французская)', 'كندا الفرنسية', 'Canadiană franceză'),
 ('Tchéquie', 'Czechia', 'Tschechien', 'Chequia', 'Cechia', 'Çekia', 'Chéquia', 'Tjeckien', 'Tjekkiet', 'チェコ', '捷克', '체코', 'Чехия', 'التشيك', 'Cehia'),
 ('Hongrie', 'Hungary', 'Ungarn', 'Hungría', 'Ungheria', 'Hungaria', 'Hungria', 'Ungern', 'Ungarn', 'ハンガリー', '匈牙利', '헝가리', 'Венгрия', 'المجر', 'Ungaria'),
 ('Pologne', 'Poland', 'Polen', 'Polonia', 'Polonia', 'Polonia', 'Polónia', 'Polen', 'Polen', 'ポーランド', '波兰', '폴란드', 'Польша', 'بولندا', 'Polonia'),
 ('Suisse romande', 'Swiss French', 'Schweiz (Französisch)', 'Suiza francesa', 'Svizzera francese', 'Zvicra frënge', 'Suíça francesa', 'Schweiz (franska)', 'Schweiz (fransk)', 'スイス (フランス語)', '瑞士法语', '스위스 프랑스어', 'Швейцария (французская)', 'سويسرا الفرنسية', 'Elveția franceză'),
 ('Suisse alémanique', 'Swiss German', 'Schweiz (Deutsch)', 'Suiza alemana', 'Svizzera tedesca', 'Zvicra gjermane', 'Suíça alemã', 'Schweiz (tyska)', 'Schweiz (tysk)', 'スイス (ドイツ語)', '瑞士德语', '스위스 독일어', 'Швейцария (немецкая)', 'سويسرا الألمانية', 'Elveția germană'),
 ('Slovénie', 'Slovenia', 'Slowenien', 'Eslovenia', 'Slovenia', 'Sllovenia', 'Eslovénia', 'Slovenien', 'Slovenien', 'スロベニア', '斯洛文尼亚', '슬로베니아', 'Словения', 'سلوفينيا', 'Slovenia'),
 ('Yougoslavie', 'Yugoslavia', 'Jugoslawien', 'Yugoslavia', 'Jugoslavia', 'Jugosllavia', 'Jugoslávia', 'Jugoslavien', 'Jugoslavien', 'ユーゴスラビア', '南斯拉夫', '유고슬라비아', 'Югославия', 'يوغوسلافيا', 'Iugoslavia'),
 ('CMS Administration', 'CMS Administration', 'CMS-Verwaltung', 'Administración del CMS', 'Amministrazione CMS', 'Administrimi i CMS', 'Administração do CMS', 'CMS-administration', 'CMS-administration', 'CMS 管理', 'CMS 管理', 'CMS 관리', 'Администрирование CMS', 'إدارة CMS', 'Administrare CMS'),
 ('Serveur Gopher', 'Gopher Server', 'Gopher-Server', 'Servidor Gopher', 'Server Gopher', 'Server Gopher', 'Servidor Gopher', 'Gopher-server', 'Gopher-server', 'Gopher サーバー', 'Gopher 服务器', 'Gopher 서버', 'Сервер Gopher', 'خادم Gopher', 'Server Gopher'),
 ('Serveur Git', 'Git Server', 'Git-Server', 'Servidor Git', 'Server Git', 'Server Git', 'Servidor Git', 'Git-server', 'Git-server', 'Git サーバー', 'Git 服务器', 'Git 서버', 'Сервер Git', 'خادم Git', 'Server Git'),
 ('Serveur FTP', 'FTP Server', 'FTP-Server', 'Servidor FTP', 'Server FTP', 'Server FTP', 'Servidor FTP', 'FTP-server', 'FTP-server', 'FTP サーバー', 'FTP 服务器', 'FTP 서버', 'Сервер FTP', 'خادم FTP', 'Server FTP'),
 ('JURON Administration', 'JURON Administration', 'JURON-Verwaltung', 'Administración del JURON', 'Amministrazione JURON', 'Administrimi i JURON', 'Administração do JURON', 'JURON-administration', 'JURON-administration', 'JURON 管理', 'JURON 管理', 'JURON 관리', 'Администрирование JURON', 'إدارة JURON', 'Administrare JURON'),
 ('Température et voltage', 'Temperature and Voltage', 'Temperatur und Spannung', 'Temperatura y voltaje', 'Temperatura e tensione', 'Temperatura dhe tensioni', 'Temperatura e tensão', 'Temperatur och spänning', 'Temperatur og spænding', '温度と電圧', '温度和电压', '온도 및 전압', 'Температура и напряжение', 'الحرارة والجهد', 'Temperatură și tensiune'),
]
# --- fin de la table ---

# textes propres au LaunchPad (LAUNCHPAD.PAS), meme ordre de langues
# --- debut de la table du LaunchPad ---
TL = [ ('Actualiser', 'Refresh', 'Aktualisieren', 'Actualizar', 'Aggiorna', 'Rifresko', 'Atualizar', 'Uppdatera', 'Opdater', '最新表示', '刷新', '새로 고침', 'Обновить', 'تحديث', 'Actualizează'),
 ('Ajouter au LaunchPad', 'Add to LaunchPad', 'Zum LaunchPad hinzufügen', 'Añadir al LaunchPad', 'Aggiungi al LaunchPad', 'Shto te LaunchPad', 'Adicionar ao LaunchPad', 'Lägg till i LaunchPad', 'Føj til LaunchPad', 'LaunchPad に追加', '添加到 LaunchPad', 'LaunchPad에 추가', 'Добавить в LaunchPad', 'إضافة إلى LaunchPad', 'Adaugă în LaunchPad'),
 ('Ajouter au tiroir', 'Add to drawer', 'Zur Schublade hinzufügen', 'Añadir al cajón', 'Aggiungi al cassetto', 'Shto te sirtari', 'Adicionar à gaveta', 'Lägg till i lådan', 'Føj til skuffen', 'ドロワーに追加', '添加到抽屉', '서랍에 추가', 'Добавить в ящик', 'إضافة إلى الدرج', 'Adaugă în sertar'),
 ('Ajouter au tiroir...', 'Add to drawer...', 'Zur Schublade hinzufügen...', 'Añadir al cajón...', 'Aggiungi al cassetto...', 'Shto te sirtari...', 'Adicionar à gaveta...', 'Lägg till i lådan...', 'Føj til skuffen...', 'ドロワーに追加...', '添加到抽屉...', '서랍에 추가...', 'Добавить в ящик...', 'إضافة إلى الدرج...', 'Adaugă în sertar...'),
 ('Ajouter un programme ou un dossier...', 'Add a program or folder...', 'Programm oder Ordner hinzufügen...', 'Añadir un programa o carpeta...', 'Aggiungi un programma o una cartella...', 'Shto një program ose dosje...', 'Adicionar um programa ou pasta...', 'Lägg till program eller mapp...', 'Føj et program eller en mappe til...', 'プログラムまたはフォルダーの追加...', '添加程序或文件夹...', '프로그램 또는 폴더 추가...', 'Добавить программу или папку...', 'إضافة برنامج أو مجلد...', 'Adaugă un program sau un dosar...'),
 ('Annuler le travail', 'Cancel job', 'Auftrag abbrechen', 'Cancelar trabajo', 'Annulla lavoro', 'Anulo punën', 'Cancelar trabalho', 'Avbryt utskrift', 'Annuller job', 'ジョブのキャンセル', '取消作业', '작업 취소', 'Отменить задание', 'إلغاء المهمة', 'Anulare lucrare'),
 ('Aucun travail en attente.', 'No jobs waiting.', 'Keine Aufträge in der Warteschlange.', 'No hay trabajos en espera.', 'Nessun lavoro in attesa.', 'Asnjë punë në pritje.', 'Nenhum trabalho em espera.', 'Inga utskrifter i kö.', 'Ingen job i kø.', '待機中のジョブはありません。', '没有等待的作业。', '대기 중인 작업이 없습니다.', 'Нет заданий в очереди.', 'لا توجد مهام في الانتظار.', 'Nicio lucrare în coadă.'),
 ('Entrée : déverrouiller', 'Enter: unlock', 'Eingabe: entsperren', 'Intro: desbloquear', 'Invio: sblocca', 'Enter: zhblloko', 'Enter: desbloquear', 'Enter: lås upp', 'Enter: lås op', 'Enter: ロック解除', 'Enter: 解除锁定', 'Enter: 잠금 해제', 'Enter: разблокировать', 'Enter: إلغاء القفل', 'Enter: deblocare'),
 ('Fermer le LaunchPad', 'Close LaunchPad', 'LaunchPad schließen', 'Cerrar LaunchPad', 'Chiudi LaunchPad', 'Mbyll LaunchPad', 'Fechar o LaunchPad', 'Stäng LaunchPad', 'Luk LaunchPad', 'LaunchPad を閉じる', '关闭 LaunchPad', 'LaunchPad 닫기', 'Закрыть LaunchPad', 'إغلاق LaunchPad', 'Închide LaunchPad'),
 ('Fermer le LaunchPad ? (il revient au prochain démarrage)', 'Close the LaunchPad? (it returns at next startup)', 'LaunchPad schließen? (beim nächsten Start wieder da)', '¿Cerrar el LaunchPad? (vuelve en el próximo inicio)', 'Chiudere il LaunchPad? (torna al prossimo avvio)', 'Të mbyllet LaunchPad? (kthehet në nisjen tjetër)', 'Fechar o LaunchPad? (volta no próximo arranque)', 'Stänga LaunchPad? (kommer tillbaka vid nästa start)', 'Lukke LaunchPad? (den vender tilbage ved næste start)', 'LaunchPad を閉じますか? (次回の起動時に戻ります)', '关闭 LaunchPad? (下次启动时恢复)', 'LaunchPad를 닫으시겠습니까? (다음 시작 시 복원)', 'Закрыть LaunchPad? (он вернется при следующем запуске)', 'إغلاق LaunchPad؟ (يعود عند التشغيل التالي)', 'Închideți LaunchPad? (revine la următoarea pornire)'),
 ('Fichier à imprimer :', 'File to print:', 'Zu druckende Datei:', 'Archivo a imprimir:', 'File da stampare:', 'Skedari për shtyp:', 'Ficheiro a imprimir:', 'Fil att skriva ut:', 'Fil, der skal udskrives:', '印刷するファイル:', '要打印的文件:', '인쇄할 파일:', 'Файл для печати:', 'الملف المراد طباعته:', 'Fișier de tipărit:'),
 ('Imprimante', 'Printer', 'Drucker', 'Impresora', 'Stampante', 'Printeri', 'Impressora', 'Skrivare', 'Printer', 'プリンター', '打印机', '프린터', 'Принтер', 'الطابعة', 'Imprimantă'),
 ("Imprimante - file d'attente", 'Printer - job queue', 'Drucker - Warteschlange', 'Impresora - cola de impresión', 'Stampante - coda di stampa', 'Printeri - radha e pritjes', 'Impressora - fila de espera', 'Skrivare - utskriftskö', 'Printer - udskriftskø', 'プリンター - ジョブ待ち行列', '打印机 - 作业队列', '프린터 - 작업 대기열', 'Принтер - очередь заданий', 'الطابعة - قائمة الانتظار', 'Imprimantă - lucrări'),
 ('Imprimer un fichier', 'Print a file', 'Datei drucken', 'Imprimir un archivo', 'Stampa un file', 'Shtyp një skedar', 'Imprimir um ficheiro', 'Skriv ut en fil', 'Udskriv en fil', 'ファイルの印刷', '打印文件', '파일 인쇄', 'Печать файла', 'طباعة ملف', 'Tipărire fișier'),
 ('Imprimer...', 'Print...', 'Drucken...', 'Imprimir...', 'Stampa...', 'Shtyp...', 'Imprimir...', 'Skriv ut...', 'Udskriv...', '印刷...', '打印...', '인쇄...', 'Печать...', 'طباعة...', 'Tipărire...'),
 ('Le bureau (PMSHELL) ne répond pas.', 'The desktop (PMSHELL) is not responding.', 'Die Arbeitsoberfläche (PMSHELL) reagiert nicht.', 'El escritorio (PMSHELL) no responde.', 'La scrivania (PMSHELL) non risponde.', 'Desktopi (PMSHELL) nuk përgjigjet.', 'A área de trabalho (PMSHELL) não responde.', 'Skrivbordet (PMSHELL) svarar inte.', 'Skrivebordet (PMSHELL) svarer ikke.', 'デスクトップ (PMSHELL) が応答しません。', '桌面 (PMSHELL) 没有响应。', '바탕 화면(PMSHELL)이 응답하지 않습니다.', 'Рабочий стол (PMSHELL) не отвечает.', 'سطح المكتب (PMSHELL) لا يستجيب.', 'Desktopul (PMSHELL) nu răspunde.'),
 ('Masque : * et ? (exemple : *.CMD)', 'Mask: * and ? (example: *.CMD)', 'Maske: * und ? (Beispiel: *.CMD)', 'Máscara: * y ? (ejemplo: *.CMD)', 'Maschera: * e ? (esempio: *.CMD)', 'Maska: * dhe ? (shembull: *.CMD)', 'Máscara: * e ? (exemplo: *.CMD)', 'Mönster: * och ? (exempel: *.CMD)', 'Maske: * og ? (eksempel: *.CMD)', 'マスク: * と ? (例: *.CMD)', '掩码: * 和 ? (例如: *.CMD)', '마스크: * 및 ? (예: *.CMD)', 'Маска: * и ? (пример: *.CMD)', 'القناع: * و ? (مثال: *.CMD)', 'Mască: * și ? (exemplu: *.CMD)'),
 ('Mot de passe (vide : aucun) :', 'Password (empty: none):', 'Kennwort (leer: keines):', 'Contraseña (vacía: ninguna):', 'Password (vuota: nessuna):', 'Fjalëkalimi (bosh: asnjë):', 'Palavra-passe (vazia: nenhuma):', 'Lösenord (tomt: inget):', 'Adgangskode (tom: ingen):', 'パスワード (空: なし):', '密码 (空: 无):', '암호(비우면 없음):', 'Пароль (пусто: нет):', 'كلمة المرور (فارغة: بدون):', 'Parolă (goală: niciuna):'),
 ('Mot de passe de verrouillage enregistré.', 'Lock password saved.', 'Sperrkennwort gespeichert.', 'Contraseña de bloqueo guardada.', 'Password di blocco salvata.', 'Fjalëkalimi i kyçjes u ruajt.', 'Palavra-passe de bloqueio guardada.', 'Låslösenordet har sparats.', 'Låseadgangskoden er gemt.', 'ロックのパスワードを保存しました。', '锁定密码已保存。', '잠금 암호가 저장되었습니다.', 'Пароль блокировки сохранен.', 'تم حفظ كلمة مرور القفل.', 'Parolă de blocare salvată.'),
 ('Mot de passe de verrouillage...', 'Lock password...', 'Sperrkennwort...', 'Contraseña de bloqueo...', 'Password di blocco...', 'Fjalëkalimi i kyçjes...', 'Palavra-passe de bloqueio...', 'Låslösenord...', 'Låseadgangskode...', 'ロックのパスワード...', '锁定密码...', '잠금 암호...', 'Пароль блокировки...', 'كلمة مرور القفل...', 'Parolă de blocare...'),
 ('Mot de passe incorrect', 'Incorrect password', 'Falsches Kennwort', 'Contraseña incorrecta', 'Password errata', 'Fjalëkalim i pasaktë', 'Palavra-passe incorreta', 'Fel lösenord', 'Forkert adgangskode', 'パスワードが違います', '密码不正确', '암호가 틀립니다', 'Неверный пароль', 'كلمة مرور خاطئة', 'Parolă incorectă'),
 ('Mot de passe, puis Entrée :', 'Password, then Enter:', 'Kennwort, dann Eingabe:', 'Contraseña y luego Intro:', 'Password, poi Invio:', 'Fjalëkalimi, pastaj Enter:', 'Palavra-passe e Enter:', 'Lösenord, sedan Enter:', 'Adgangskode, så Enter:', 'パスワード, Enter:', '密码, 然后按 Enter:', '암호 입력 후 Enter:', 'Пароль, затем Enter:', 'كلمة المرور ثم Enter:', 'Parola, apoi Enter:'),
 ('Nom :', 'Name:', 'Name:', 'Nombre:', 'Nome:', 'Emri:', 'Nome:', 'Namn:', 'Navn:', '名前:', '名称:', '이름:', 'Имя:', 'الاسم:', 'Nume:'),
 ('OS/2 - système verrouillé', 'OS/2 - system locked', 'OS/2 - System gesperrt', 'OS/2 - sistema bloqueado', 'OS/2 - sistema bloccato', 'OS/2 - sistemi i kyçur', 'OS/2 - sistema bloqueado', 'OS/2 - systemet är låst', 'OS/2 - systemet er låst', 'OS/2 - システムのロック', 'OS/2 - 系统已锁定', 'OS/2 - 시스템 잠김', 'OS/2 - система заблокирована', 'OS/2 - النظام مقفل', 'OS/2 - sistem blocat'),
 ('Programme, fichier ou dossier (chemin complet) :', 'Program, file or folder (full path):', 'Programm, Datei oder Ordner (vollständiger Pfad):', 'Programa, archivo o carpeta (ruta completa):', 'Programma, file o cartella (percorso completo):', 'Program, skedar ose dosje (shtegu i plotë):', 'Programa, ficheiro ou pasta (caminho completo):', 'Program, fil eller mapp (fullständig sökväg):', 'Program, fil eller mappe (fuld sti):', 'プログラム、ファイルまたはフォルダー (フルパス):', '程序、文件或文件夹 (完整路径):', '프로그램, 파일 또는 폴더(전체 경로):', 'Программа, файл или папка (полный путь):', 'برنامج أو ملف أو مجلد (المسار الكامل):', 'Program, fișier sau dosar (cale completă):'),
 ('Rechercher', 'Find', 'Suchen', 'Buscar', 'Trova', 'Kërko', 'Procurar', 'Sök', 'Søg', '検索', '查找', '찾기', 'Поиск', 'بحث', 'Caută'),
 ('Rechercher des objets', 'Find Objects', 'Objekte suchen', 'Buscar objetos', 'Trova oggetti', 'Kërko objekte', 'Procurar objetos', 'Sök objekt', 'Søg efter objekter', 'オブジェクトの検索', '查找对象', '개체 찾기', 'Поиск объектов', 'البحث عن كائنات', 'Caută obiecte'),
 ('Retirer cet objet', 'Remove this object', 'Dieses Objekt entfernen', 'Quitar este objeto', 'Rimuovi questo oggetto', 'Hiq këtë objekt', 'Remover este objeto', 'Ta bort det här objektet', 'Fjern dette objekt', 'このオブジェクトを削除', '删除此对象', '이 개체 제거', 'Убрать этот объект', 'إزالة هذا الكائن', 'Elimină acest obiect'),
 ('Verrouillage', 'Lockup', 'Sperren', 'Bloqueo', 'Blocco', 'Kyçja', 'Bloqueio', 'Lås', 'Lås', 'ロック', '锁定', '잠금', 'Блокировка', 'القفل', 'Blocare'),
 ('Verrouillage sans mot de passe.', 'Lock without password.', 'Sperre ohne Kennwort.', 'Bloqueo sin contraseña.', 'Blocco senza password.', 'Kyçje pa fjalëkalim.', 'Bloqueio sem palavra-passe.', 'Lås utan lösenord.', 'Låsning uden adgangskode.', 'パスワードなしでロックします。', '无密码锁定。', '암호 없이 잠급니다.', 'Блокировка без пароля.', 'قفل بدون كلمة مرور.', 'Blocare fără parolă.'),
]
# --- fin de la table du LaunchPad ---


RO852 = str.maketrans('șțȘȚ', 'şţŞŢ')

def enc(txt, cd):
    if cd is None:
        return cp864.visual(txt)
    if cd == 'cp852':
        txt = txt.translate(RO852)
    return txt.encode(cd)


def lit(b):
    """octets -> expression Pascal : 'texte'#$82..., coupee en lignes"""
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
            cur += '#39' if x == 39 else '#$%02X' % x
        if len(cur) > 70 and not inq:
            parts.append(cur)
            cur = ''
    if inq:
        cur += "'"
    if cur:
        parts.append(cur)
    if not parts:
        return "''"
    return ('\n        + ').join(parts)


def thash(b):
    h = 0
    for x in b:
        h = (h * 31 + x) & 0xFFFF
    return h % 512


BEGIN = '{ --- debut des traductions du bureau (TOOLS/MKSHELTX.PY) --- }'
END = '{ --- fin des traductions du bureau --- }'

def ev(e):
    r = ''
    for t in re.findall(r"'(?:[^']|'')*'|#\$[0-9A-Fa-f]+|#\d+", e):
        if t.startswith("'"):
            r += t[1:-1].replace("''", "'")
        elif t.startswith('#$'):
            r += chr(int(t[2:], 16))
        else:
            r += chr(int(t[1:]))
    return r


def gen(table):
    """lignes Pascal de TrIdx et TrGet pour la table"""
    out = [BEGIN,
           '{ ECRIT PAR TOOLS/MKSHELTX.PY : modifier les textes dans cet outil.',
           '  TrIdx : numero du texte francais S (-1 : sans traduction), par le',
           '  hachage H = (H * 31 + octet) And $FFFF, Mod 512 ; TrGet : texte K',
           '  dans la langue Lg (1 a 14, voir LangTr). }',
           'Function TrIdx(S : String) : LongInt;',
           'Var H, J : LongInt;',
           'Begin',
           '  TrIdx := -1;',
           '  H := 0;',
           '  For J := 1 To Length(S) Do H := (H * 31 + Ord(S[J])) And $FFFF;',
           '  Case H Mod 512 Of']
    buckets = {}
    seen = set()
    rows = []
    for row in table:
        fr = row[0]
        if fr in seen:
            sys.exit('texte en double : ' + fr)
        seen.add(fr)
        fb = fr.encode('cp850')
        if len(fb) > 255:
            sys.exit('trop long : ' + fr)
        bs = []
        for txt, cd, lg in zip(row[1:], CODECS, LANGS):
            b = enc(txt, cd)
            if len(b) > 255:
                sys.exit('trop long (%s, %d octets) : %s' % (lg, len(b), txt))
            bs.append(b)
        k = len(rows)
        rows.append((fb, bs))
        buckets.setdefault(thash(fb), []).append(k)
    for h in sorted(buckets):
        ks = buckets[h]
        out.append('    %d :' % h)
        for n, k in enumerate(ks):
            pre = '      If' if n == 0 else '      Else If'
            out.append('%s S = %s Then TrIdx := %d' % (pre, lit(rows[k][0]), k) + (';' if n == len(ks) - 1 else ''))
    out += ['  End;', 'End;', '',
            'Function TrGet(K, Lg : LongInt) : String;',
            'Var R : String;',
            'Begin',
            "  R := '';",
            '  Case K Of']
    for k, (fb, bs) in enumerate(rows):
        out.append('    %d :' % k)
        out.append('      Case Lg Of')
        for lg, b in enumerate(bs, 1):
            out.append('        %d : R := %s;' % (lg, lit(b)))
        out.append('      End;')
    out += ['  End;', '  TrGet := R;', 'End;', END]
    return out, rows


def write(path, out):
    src = open(path, encoding='latin-1', newline='').read()
    nl = '\r\n' if '\r\n' in src else '\n'
    a = src.index(BEGIN)
    b = src.index(END) + len(END)
    src = src[:a] + nl.join(out) + src[b:]
    open(path, 'w', encoding='latin-1', newline='').write(src)
    return src, a, b


out, rows = gen(T)
src, a, b = write(SRC, out)

# LaunchPad (LAUNCHPAD.PAS) : ses propres textes (TL) et ceux du bureau
# qu'il affiche aussi (Annuler, noms d'objets...)
LPSRC = os.path.join(ROOT, 'LAUNCHPAD.PAS')
lp = open(LPSRC, encoding='latin-1').read()
lits = set()
for m in re.finditer(r"(?:'(?:[^']|'')*'|#\$?[0-9A-Fa-f]+)+", lp):
    lits.add(ev(m.group(0)))
lpt = [r for r in T if r[0].encode('cp850').decode('latin-1') in lits] + TL
lout, lrows = gen(lpt)
write(LPSRC, lout)
print('MKSHELTX :', len(lrows), 'textes ecrits dans LAUNCHPAD.PAS')


# textes des appels d'affichage sans traduction
HOOKS = ('ShowMsg', 'NewItem', 'MenuAddX', 'MenuAdd', 'MenuAddC', 'MenuSubBegin', 'OpenFolder', 'SecButton',
         'NbText', 'NbItem', 'NbComboItem', 'GbAdd', 'NbCheck', 'NbButton', 'GText')
LIT = re.compile(r"^(\s*('(?:[^']|'')*'|#\$?[0-9A-Fa-f]+)\s*(\+\s*)?)+$")


def args_at(s, j):
    depth = 1
    args = []
    cur = ''
    q = False
    while depth > 0 and j < len(s):
        ch = s[j]
        if q:
            cur += ch
            if ch == "'":
                if s[j + 1] == "'":
                    cur += "'"
                    j += 1
                else:
                    q = False
        elif ch == "'":
            q = True
            cur += ch
        elif ch in '([':
            depth += 1
            cur += ch
        elif ch in ')]':
            depth -= 1
            if depth == 0:
                args.append(cur.strip())
                break
            cur += ch
        elif ch == ',' and depth == 1:
            args.append(cur.strip())
            cur = ''
        else:
            cur += ch
        j += 1
    return args


code = re.sub(r"\{[^}]*\}", '', src[:a] + src[b:])
have = set(r[0] for r in rows)
miss = set()
for h in HOOKS:
    for m in re.finditer(r'(?<![A-Za-z0-9_])' + h + r'\s*\(', code):
        for x in args_at(code, m.end()):
            if x and "'" in x and LIT.match(x):
                v = ev(x)
                if re.search('[A-Za-z]', v) and len(v) > 1 and ':\\' not in v and not v.upper().endswith('.EXE') \
                   and v.encode('latin-1') not in have:
                    miss.add(v)
for m in sorted(miss):
    print('sans traduction :', m.encode('latin-1', 'replace').decode('cp850', 'replace'))
print('MKSHELTX :', len(rows), 'textes ecrits dans PMSHELL.PAS')
