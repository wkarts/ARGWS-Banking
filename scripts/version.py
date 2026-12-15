"""Versao minima pelo VERSION. Commits posteriores recebem o proximo patch livre."""
import json, os, re, subprocess, sys
from pathlib import Path

def git(*args):
    return subprocess.check_output(['git',*args],text=True).strip().splitlines()

def choose(floor,tags,at_head):
    def versions(values):
        return [tuple(map(int,tag[1:].split('.'))) for tag in values if re.fullmatch(r'v\d+\.\d+\.\d+',tag)]
    minimum=tuple(map(int,floor.split('.')))
    current=versions(at_head)
    if current:
        version=max(current)
    else:
        a,b,c=max(versions(tags) or [(0,0,0)])
        version=max(minimum,(a,b,c+1))
    return '.'.join(map(str,version))

def stamp(version):
    if not re.fullmatch(r'\d+\.\d+\.\d+',version):raise ValueError(version)
    for file in ['php/composer.json','examples/php/composer.json','python/pyproject.toml','docs/INSTALACAO.md','README.md']:
        p=Path(file)
        p.write_text(p.read_text(encoding='utf-8').replace(Path('VERSION').read_text().strip(),version),encoding='utf-8')
    Path('VERSION').write_text(version+'\n')

if __name__=='__main__':
    result=choose(Path('VERSION').read_text().strip(),git('tag','-l'),git('tag','--points-at','HEAD'))
    print(result)
    if '--stamp' in sys.argv:stamp(result)
