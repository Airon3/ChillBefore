# 🧊 ChillBefore

Il frigo che ti avvisa prima che le cose scadano.

- Inventario con scadenze e semaforo 🔴🟡🟢
- Ricerca dei prodotti dal codice a barre (Open Food Facts)
- Dove mettere ogni prodotto nel frigo
- Ricette con quello che hai, attente alle allergie (Groq o Gemini)
- Standby per risparmiare energia
- Modalità touch: tastiera su schermo e scorrimento col dito (⚙️ → Schermo touch)

## Installazione su Raspberry Pi 5

Serve Raspberry Pi OS (64-bit) con desktop. Nel Terminale:

```bash
git clone https://github.com/Airon3/chillbefore.git ~/chillbefore
cd ~/chillbefore
bash installa.sh
sudo reboot
```

Per portare i dati dal PC, copia `frigo.db`, `chiave.txt` e `chiave_groq.txt`
dentro `~/chillbefore` **prima** di lanciare `bash installa.sh`.

## Aggiornare

Sullo schermo del frigo: **⚙️ → 🔄 Cerca aggiornamenti**.
Prima di aggiornare viene fatta una copia di `frigo.db` nella cartella `backup/` (le ultime 10).

Dal Terminale, in alternativa: `cd ~/chillbefore && git pull && sudo systemctl restart chillbefore`

## Su Windows

Serve Python 3. Doppio clic su `avvia-windows.bat`, oppure `py server.py`
e poi apri http://127.0.0.1:8000

## Comandi utili sul Raspberry

| Cosa | Comando |
|---|---|
| Uscire dallo schermo intero | ⚙️ → 🚪 Esci dallo schermo intero (o `Alt+F4`) |
| Riaprire l'app | menu → Accessori → ChillBefore |
| Riavviare il server | `sudo systemctl restart chillbefore` |
| Vedere gli errori | `journalctl -u chillbefore -n 30` |
| Togliere l'avvio automatico | `bash ~/chillbefore/disinstalla.sh` |

## Spegnere lo schermo in standby

In ⚙️ spunta **Spegni davvero lo schermo in standby**. Sul Raspberry:
- schermo touch ufficiale: spegne la retroilluminazione;
- schermo HDMI: toglie il segnale con `wlopm` e il pannello si spegne da solo.
  Si riaccende toccando lo schermo o premendo un tasto.

Per provare senza aspettare: `python3 ~/chillbefore/server.py --prova-schermo`
(lo schermo si spegne 6 secondi e si riaccende).

### Se lo schermo non si riaccende

Su alcune versioni recenti di Raspberry Pi OS (labwc 0.20) un pannello HDMI spento a lungo
può restare nero. Con una tastiera o dal telefono via SSH:

```bash
wlr-randr --output HDMI-A-1 --on --preferred
# se non basta:
sudo systemctl restart lightdm
```

Se succede, togli la spunta in ⚙️: lo standby torna a essere solo lo schermo nero.

## Dati

Prodotti, persone e impostazioni sono in `frigo.db`; le chiavi delle AI in
`chiave_groq.txt` e `chiave.txt`. Sono esclusi da Git (`.gitignore`) e non
vengono mai pubblicati né toccati dagli aggiornamenti.
