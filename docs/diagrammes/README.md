# Sources des diagrammes

Modifier la source, puis régénérer l'image dans `docs/` :

```bash
plantuml -tpng -o .. cas-utilisation.puml classes.puml sequence-pointage.puml
dot -Tpng -Gdpi=110 mcd.dot -o ../mcd.png
```
