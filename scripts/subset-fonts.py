# Cuts the full Google fonts down to the letters in src/index.html. Run again after adding or changing texts:
#   python3 scripts/subset-fonts.py <folder with the full .ttf files>
import sys, subprocess
src = sys.argv[1]; s = open('src/index.html', encoding='utf8').read()
open('/tmp/glyphs.txt', 'w', encoding='utf8').write(''.join(sorted(set(s))) + ''.join(map(chr, range(32, 383))))
F = [('TitanOne-Regular', 'titan', 'Titan One', '400'), ('Figtree%5Bwght%5D', 'figtree', 'Figtree', '300 900'), ('DelaGothicOne-Regular', 'dela', 'Dela Gothic One', '400'),
     ('ZCOOLKuaiLe-Regular', 'zcool', 'ZCOOL KuaiLe', '400'), ('Jua-Regular', 'jua', 'Jua', '400'), ('Lalezar-Regular', 'lalezar', 'Lalezar', '400'), ('Baloo2%5Bwght%5D', 'baloo', 'Baloo 2', '400 800')]
css = ''
for f, o, fam, w in F:
    subprocess.check_call(['pyftsubset', f'{src}/{f}.ttf', '--text-file=/tmp/glyphs.txt', '--layout-features=*', '--flavor=woff2', f'--output-file=assets/fonts/{o}.woff2'])
    css += f"@font-face{{font-family:'{fam}';font-weight:{w};font-display:swap;src:url({o}.woff2) format('woff2')}}\n"
open('assets/fonts/fonts.css', 'w').write(css)
