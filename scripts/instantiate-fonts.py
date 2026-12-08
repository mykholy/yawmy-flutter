"""Create correctly registered static font weights from licensed variable fonts."""
from pathlib import Path
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

ROOT = Path(__file__).resolve().parents[1] / "assets/fonts"
WEIGHTS = (400, 500, 600, 700, 800)
for family in ("Alexandria", "Manrope"):
    for weight in WEIGHTS:
        with TTFont(ROOT / f"{family}.ttf") as source:
            instance = instantiateVariableFont(source, {"wght": weight}, inplace=False, updateFontNames=True)
            if instance["OS/2"].usWeightClass != weight:
                raise ValueError(f"Unexpected weight metadata: {family} {weight}")
            instance.save(ROOT / f"{family}-{weight}.ttf")
            instance.close()
