/* LXDEMO.H - numeros des ressources de LXDEMO (exemple de RC, OS2-Zero)
   Inclus par LXDEMO.RC ; les memes valeurs sont des constantes de
   LXDEMO.PAS. IDM() est une macro a parametres (demande 276). */

#ifndef LXDEMO_H
#define LXDEMO_H

#define ID_LXDEMO     1              /* fenetre principale : menu, touches */

#define IDM_BASE      100
#define IDM(n)        (IDM_BASE + (n))

#define IDM_FICHIER   IDM(0)         /* 100 */
#define IDM_APROPOS   IDM(1)         /* 101 */
#define IDM_QUITTER   IDM(2)         /* 102 */
#define IDM_VUE       IDM(10)        /* 110 */
#define IDM_BITMAP    IDM(11)        /* 111 */
#define IDM_POLICE    IDM(12)        /* 112 */
#define IDM_ASSOC     IDM(13)        /* 113 */

#define IDD_APROPOS   500            /* boite de dialogue A propos */

#define IDB_IMAGE     10             /* BITMAP (BMP de Windows converti) */
#define IDF_BLOC      20             /* FONT (police .FNT de Windows convertie) */
#define IDA_ASSOC     30             /* ASSOCTABLE */

#define IDS_TITRE     1              /* chaines (STRINGTABLE) */
#define IDS_BITMAP    2
#define IDS_POLICE    3
#define IDS_ASSOC     4
#define IDS_AIDE      5

#endif
