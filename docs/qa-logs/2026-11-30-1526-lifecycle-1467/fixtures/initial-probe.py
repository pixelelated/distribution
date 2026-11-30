# Guest side, #1526/#1467: call the reads SystemdAdapter.initial() makes,
# against the live raofflineproxy.service, from the installed modules, and
# print a traceback for any that raises. Reads only; nothing is written.
import sys
import time
import traceback
from pathlib import Path

from raofflineproxy import lifecycle_systemd as ls
from raofflineproxy.lifecycle import read_record, identity
from raofflineproxy.quiescence import FILES

import tempfile
adapter = ls.SystemdAdapter(Path(tempfile.mkdtemp(prefix='qa1467-')), {'request': {'mode': 'disable'}})
counts = {}
rounds = int(sys.argv[1]) if len(sys.argv) > 1 else 50
for i in range(rounds):
    steps = []
    try:
        steps.append('settings'); adapter.settings()
        steps.append('marker'); ls.marker()
        steps.append('show'); unit = adapter.show()
        steps.append('browser_absent'); ls.browser_absent()
        steps.append('service.json'); info = read_record(FILES.root / 'service.json')
        pid = int(unit['MainPID'])
        steps.append('identity'); identity(pid)
        steps.append('socket_listening'); ls.socket_listening(pid)
        steps.append('resolve_cgroup'); ls.resolve_cgroup(unit['ControlGroup'], pid)
        counts['ok'] = counts.get('ok', 0) + 1
    except Exception as exc:
        key = '%s at %s' % (type(exc).__name__, steps[-1])
        counts[key] = counts.get(key, 0) + 1
        if counts[key] == 1:
            print('--- first %s (round %d)' % (key, i))
            traceback.print_exc(file=sys.stdout)
    time.sleep(0.05)
print(counts)
