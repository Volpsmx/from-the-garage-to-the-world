import os
HERE = os.path.dirname(os.path.abspath(__file__))
os.makedirs(os.path.join(HERE, 'chars_out'), exist_ok=True)
import chars2, layout
chars2.build_all(os.path.join(HERE, 'chars_out'))
project = os.path.abspath(os.path.join(HERE, '..', '..'))
layout.export(project)
print('Art regenerated into', project)
