# Milzu atskaņotājs

3D vide Godot dzinī: pilsētas laukumā stāv milzīgs vinila atskaņotājs (mans Blender modelis no iepriekšējā darba, palielināts 40 reizes). Pa to var staigāt apkārt, uzkāpt uz virsmas un uz plates, kas griežas, un ieiet tā iekšpusē, kur ir motors un elektronika. Pa ielu brauc mašīna, kas apstājas pie luksofora.

![Sākuma ekrāns](screenshots/01_sakums.jpg)

## Izmēģināt

- **Pārlūkā:** https://IlyaPoloz.github.io/big-vinyl-player/
- **Lejupielādēt (Windows / macOS / Linux):** [Releases](../../releases)

macOS versija nav parakstīta ar Apple izstrādātāja sertifikātu, tāpēc macOS raksta, ka lietotne ir „bojāta“. Pēc izpakošanas terminālī palaid (lietotni var ievilkt termināļa logā):

```
xattr -cr "Milzu atskaņotājs.app"
```

Pēc tam lietotne atveras ar dubultklikšķi.

## Ekrānuzņēmumi

![Iela ar gājēju pāreju](screenshots/03_iela.jpg)
*Iela ar gājēju pāreju, fonā atskaņotājs*

![Luksofors](screenshots/02_luksofors.jpg)
*Mašīna gaida pie sarkanās gaismas, gājējiem deg zaļā*

![Atskaņotāja virsma](screenshots/04_virsma.jpg)
*Uz atskaņotāja virsmas pie tonarma*

![Uz plates](screenshots/05_uz_plates.jpg)
*Uz plates, kas griežas*

![Mašīntelpa](screenshots/06_iekspuse.jpg)
*Mašīntelpa atskaņotāja iekšpusē*

![Vadība](screenshots/07_vadiba.jpg)
*Vadības palīdzība (H)*

## Projekta struktūra

```
project/            Godot 4.7 projekts (atvērt project/project.godot)
  assets/models/    vinyl_player.glb (Blender modelis glTF formātā)
  assets/kenney/    Kenney modeļi (ceļi, mājas, koki, mašīnas)
  assets/audio/     mūzika un skaņas
  scenes/           main.tscn, player.tscn
  scripts/          spēlētājs, atskaņotājs, mašīna, luksofors, saskarne
  shaders/          koka, vinila un zāles materiāli
blender/            md4.blend (oriģinālais modelis) un vinyl_player_world.blend
docs/               Web versija (GitHub Pages)
```
