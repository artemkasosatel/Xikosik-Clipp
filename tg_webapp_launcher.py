# Xikosik Clipp Studio 3.1.1 · Windows x64
import sys
from assets.core311 import tg_webapp_launcher as _studio
if __name__ == "__main__":
    _studio.run_studio_entry()
else:
    sys.modules[__name__] = _studio
