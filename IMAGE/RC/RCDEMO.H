/* RCDEMO.H - numeros des ressources de RCDEMO (exemple de RC, OS2-Zero)
   Inclus par RCDEMO.RC ; les memes valeurs sont des constantes de
   RCDEMO.PAS. */

#ifndef RCDEMO_H
#define RCDEMO_H

#define ID_RCDEMO     1        /* fenetre principale : icone, menu, touches */

#define IDM_FICHIER   100
#define IDM_APROPOS   101
#define IDM_QUITTER   102
#define IDM_OPTIONS   200
#define IDM_BLEU      201
#define IDM_ROUGE     202
#define IDM_AIDE      300

#define IDD_APROPOS   500      /* boite de dialogue A propos */
#define IDC_SON       501
#define IDC_BLEU      502
#define IDC_ROUGE     503
#define IDC_NOM       504

#define IDS_TITRE     1        /* chaines (STRINGTABLE) */
#define IDS_BONJOUR   2
#define IDS_BLEU      3
#define IDS_ROUGE     4
#define IDS_AIDE      17

#define IDH_TABLE     1000     /* aide (HELPTABLE / HELPSUBTABLE) */
#define IDH_SOUS      1001

#endif
