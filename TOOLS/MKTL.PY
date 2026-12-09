# MKTL.PY - fabrique le schema TL compact de la Messagerie Telegram et
# l'ecrit directement dans APPS/TELEGRAM.PAS (pas de fichier inclus : le
# bloc entre les lignes "{ --- Schema TL : debut ..." et
# "{ --- Schema TL : fin ---" est remplace).
#
#   python3 TOOLS/MKTL.PY api.tl mtproto.tl APPS/TELEGRAM.PAS
#
# api.tl et mtproto.tl : schema publie de l'API de Telegram (par exemple
# Telegram/SourceFiles/mtproto/scheme/ du client Telegram Desktop). Le
# programme declare la couche (layer) du fichier api.tl ("// LAYER n") dans
# invokeWithLayer : le serveur repond alors avec exactement ces
# constructeurs.
#
# Le schema compact donne, pour chaque constructeur (types seulement, pas
# les fonctions), son identifiant et la liste de ses champs : genre du
# champ, condition (champ de drapeaux et bit) et numero du nom. Il permet
# au programme de decoder n'importe quelle reponse du serveur en arbre
# (noeuds nommes) sans code ecrit a la main pour chaque objet.
#
# Codage : octets en base 64 (alphabet A-Z a-z 0-9 + /), en chaines de 248
# caracteres au plus.
#   constructeur : id (4 octets, petit-boutiste), nombre de champs (1 octet),
#     puis pour chaque champ 4 octets :
#       genre (bits 0-3) et genre des elements d'un vecteur (bits 4-7) ;
#       condition : 0 toujours, sinon numero du champ # (1 a 3, bits 5-6)
#         et numero du bit (bits 0-4) ;
#       numero du nom (2 octets, dans la table des noms, a partir de 1).
#   genres : 0 #, 1 int, 2 long, 3 double, 4 string, 5 bytes, 6 int128,
#     7 int256, 8 true (rien), 9 objet en boite (identifiant puis champs),
#     10 Vector<> en boite, 11 vector<> nu (nombre puis elements),
#     12 objet nu (non gere : le decodage s'arrete).
#   noms : tous les noms de champs, separes par des espaces.
# Les constantes TL_... (identifiants des constructeurs et des fonctions
# dont le programme se sert) sont aussi ecrites dans le bloc.
# Le source contient deja le resultat : la construction (BUILD.sh,
# BUILD.BAT) n'a pas besoin de Python.
import sys, re, base64

api, mtp, dst = sys.argv[1], sys.argv[2], sys.argv[3]
BEGIN = '{ --- Schema TL : debut (bloc ecrit par TOOLS/MKTL.PY, ne pas modifier a la main) --- }'
END = '{ --- Schema TL : fin --- }'

WANT = '''resPQ server_DH_params_ok server_DH_params_fail server_DH_inner_data dh_gen_ok dh_gen_retry dh_gen_fail
rpc_result rpc_error msg_container gzip_packed msgs_ack bad_server_salt bad_msg_notification
new_session_created pong ping http_wait msg_detailed_info msg_new_detailed_info future_salts msgs_state_info
msg_resend_req msgs_all_info msgs_state_req destroy_session_ok destroy_session_none
req_pq_multi req_DH_params set_client_DH_params p_q_inner_data_dc client_DH_inner_data
boolTrue boolFalse vector user userEmpty userStatusOnline userStatusOffline userStatusRecently
userStatusLastWeek userStatusLastMonth userStatusEmpty userProfilePhoto
chat chatForbidden chatEmpty channel channelForbidden
message messageService messageEmpty peerUser peerChat peerChannel
inputPeerEmpty inputPeerSelf inputPeerUser inputPeerChat inputPeerChannel inputUser inputUserSelf inputChannel
dialog dialogFolder messages.dialogs messages.dialogsSlice messages.dialogsNotModified
messages.messages messages.messagesSlice messages.channelMessages messages.messagesNotModified
auth.sentCode auth.sentCodeSuccess auth.authorization auth.authorizationSignUpRequired
auth.sentCodeTypeApp auth.sentCodeTypeSms auth.sentCodeTypeCall auth.sentCodeTypeFlashCall
auth.sentCodeTypeEmailCode auth.sentCodeTypeFragmentSms auth.sentCodeTypeFirebaseSms auth.sentCodeTypeSetUpEmailRequired
codeSettings account.password inputCheckPasswordSRP inputCheckPasswordEmpty
passwordKdfAlgoSHA256SHA256PBKDF2HMACSHA512iter100000SHA256ModPow
updates.state updates.differenceEmpty updates.difference updates.differenceSlice updates.differenceTooLong
updateShortMessage updateShortChatMessage updateShort updatesCombined updates updateShortSentMessage updatesTooLong
updateNewMessage updateNewChannelMessage updateMessageID updateReadHistoryInbox updateReadHistoryOutbox
updateUserStatus updateEditMessage updateDeleteMessages updateReadChannelInbox updateChannelTooLong
messageMediaPhoto messageMediaDocument messageMediaEmpty messageMediaGeo messageMediaContact messageMediaWebPage
messageMediaPoll messageMediaVenue messageMediaGeoLive messageMediaDice messageMediaStory
photo photoEmpty photoSize photoCachedSize photoStrippedSize photoSizeProgressive photoSizeEmpty
document documentEmpty documentAttributeVideo documentAttributeFilename documentAttributeAudio documentAttributeSticker
documentAttributeAnimated documentAttributeImageSize
inputFile inputFileBig inputMediaUploadedPhoto inputMediaUploadedDocument inputPhotoFileLocation
inputDocumentFileLocation upload.file upload.fileCdnRedirect auth.exportedAuthorization
contacts.contacts contacts.contactsNotModified contacts.resolvedPeer contact config dcOption nearestDc
messageActionChatCreate messageActionChatAddUser messageActionChatDeleteUser messageActionChatJoinedByLink
messageActionPhoneCall messageActionPinMessage messageActionChatEditTitle messageActionChannelCreate
messageEntityBold messageReplyHeader messageFwdHeader
invokeWithLayer initConnection help.getConfig help.getNearestDc auth.sendCode auth.signIn auth.logOut
auth.exportAuthorization auth.importAuthorization account.getPassword auth.checkPassword
messages.getDialogs messages.getHistory messages.sendMessage messages.sendMedia messages.readHistory
channels.readHistory updates.getState updates.getDifference upload.saveFilePart upload.saveBigFilePart
upload.getFile contacts.getContacts contacts.resolveUsername users.getUsers account.updateStatus
messages.setTyping sendMessageTypingAction help.getCountriesList help.countriesList help.country
help.countryCode'''.split()

KINDS = {'#': 0, 'int': 1, 'long': 2, 'double': 3, 'string': 4, 'bytes': 5, 'int128': 6, 'int256': 7, 'true': 8}

def kind(t):
    if t in KINDS:
        return KINDS[t], 0
    if t.startswith('Vector<'):
        e, _ = kind(t[7:-1])
        return 10, e
    if t.startswith('vector<'):
        e, _ = kind(t[7:-1])
        return 11, e
    if t.startswith('%'):
        return 12, 0
    last = t.split('.')[-1]
    if last[:1].isupper():
        return 9, 0
    return 12, 0

def parse(src):
    cons, funcs = [], {}
    sect = 'types'
    for line in src.split('\n'):
        line = line.strip()
        if line.startswith('---functions---'):
            sect = 'f'; continue
        if line.startswith('---types---'):
            sect = 'types'; continue
        m = re.match(r'^([a-zA-Z0-9_.]+)#([0-9a-f]+) (.*)= ([A-Za-z0-9_.<>%!]+);', line)
        if not m:
            continue
        name, cid, args, res = m.groups()
        if sect != 'types':
            funcs[name] = int(cid, 16)
            continue
        fl = []
        for a in args.split():
            if a.startswith('{') or a.startswith('['):
                continue
            n, t = a.split(':', 1)
            cond = None
            if '?' in t:
                c, t = t.split('?')
                f, b = c.split('.')
                cond = (f, int(b))
            fl.append((n, t, cond))
        cons.append((name, int(cid, 16), fl))
    return cons, funcs

atext = open(api).read()
layer = int(re.search(r'// LAYER (\d+)', atext).group(1))
c1, f1 = parse(atext)
c2, f2 = parse(open(mtp).read())
cons = c2 + c1
funcs = dict(f2); funcs.update(f1)
seen = set(); uniq = []
for c in cons:
    if c[1] in seen:
        continue
    seen.add(c[1]); uniq.append(c)
cons = uniq

names = []
nix = {}
for _, _, fl in cons:
    for n, _, _ in fl:
        if n not in nix:
            names.append(n); nix[n] = len(names)

out = bytearray()
for name, cid, fl in cons:
    out += cid.to_bytes(4, 'little')
    assert len(fl) < 256
    out.append(len(fl))
    flagf = [n for n, t, _ in fl if t == '#']
    for n, t, cond in fl:
        k, e = kind(t)
        out.append(k | (e << 4))
        if cond:
            fi = flagf.index(cond[0]) + 1
            assert fi <= 3 and cond[1] < 32
            out.append((fi << 5) | cond[1])
        else:
            out.append(0)
        out += nix[n].to_bytes(2, 'little')

b64 = base64.b64encode(bytes(out)).decode()
nm = ' '.join(names)
L = 248
data = [b64[i:i + L] for i in range(0, len(b64), L)]
nml = [nm[i:i + L] for i in range(0, len(nm), L)]

byname = {c[0]: c[1] for c in cons}
byname.update(funcs)
consts = []
pas = set()
for w in WANT:
    if w not in byname:
        print('absent du schema :', w)
        continue
    pn = 'TL_' + w.replace('.', '_')
    assert pn.lower() not in pas, pn
    pas.add(pn.lower())
    consts.append('  %s = LongInt($%08X);' % (pn, byname[w]))

blk = [BEGIN,
       '{ couche %d : %d constructeurs, %d noms de champs, %d octets }' % (layer, len(cons), len(names), len(out)),
       'Const',
       '  TlLayer = %d;' % layer,
       '  TlNCons = %d;' % len(cons),
       '  TlNBytes = %d;' % len(out),
       '  TlNNames = %d;' % len(names),
       '  TlDataN = %d;' % len(data),
       '  TlNameN = %d;' % len(nml)]
blk += consts
blk.append('  TlData : Array[0..%d] Of String[%d] = (' % (len(data) - 1, L))
blk += ["    '%s'%s" % (d, ',' if i < len(data) - 1 else ');') for i, d in enumerate(data)]
blk.append('  TlNames : Array[0..%d] Of String[%d] = (' % (len(nml) - 1, L))
blk += ["    '%s'%s" % (d, ',' if i < len(nml) - 1 else ');') for i, d in enumerate(nml)]
blk.append(END)

src = open(dst, encoding='latin-1').read()
a = src.index(BEGIN)
b = src.index(END) + len(END)
src = src[:a] + '\n'.join(blk) + src[b:]
open(dst, 'w', encoding='latin-1', newline='').write(src)
print('couche', layer, ':', len(cons), 'constructeurs,', len(names), 'noms,', len(out), 'octets,',
      len(data) + len(nml), 'lignes')
