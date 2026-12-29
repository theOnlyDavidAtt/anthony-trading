# Anthony Trading

Trading-Journal und Trading-Pläne mit Login. Die Seite läuft über GitHub Pages, die Daten liegen in Supabase.

- `index.html`: die ganze App
- `supabase.js`: Bibliothek supabase-js 2.121.0 (MIT-Lizenz)
- `schema.sql`: Tabelle, Bildspeicher und Zugriffsregeln

Der Schlüssel in `index.html` ist der öffentliche Schlüssel und darf sichtbar sein. Jedes Konto kann nur die eigenen Daten lesen.
