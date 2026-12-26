# Xikosik Clipp Studio 3.1.1 · Windows x64
import sys
from assets.core311 import subtitles_plugin as _studio
if __name__ == "__main__":
    _studio.launch_unified()
else:
    sys.modules[__name__] = _studio
