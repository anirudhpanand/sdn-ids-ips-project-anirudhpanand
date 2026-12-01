import pytest

from src.network import demo


def test_check_does_not_require_root_or_start_processes(monkeypatch, capsys):
    monkeypatch.setattr(demo.sys, 'argv', ['demo', '--check'])
    monkeypatch.setattr(demo.sys, 'platform', 'linux')
    monkeypatch.setattr(demo.shutil, 'which', lambda name: '/usr/bin/' + name)
    monkeypatch.setattr(demo.importlib, 'import_module', lambda name: None)
    monkeypatch.setattr(demo.os, 'geteuid', lambda: 1000)
    monkeypatch.setattr(demo.subprocess, 'Popen', lambda *a, **kw: pytest.fail('started a process'))
    demo.main()
    assert 'are available' in capsys.readouterr().out


def test_missing_dependencies_reported_together(monkeypatch, capsys):
    monkeypatch.setattr(demo.sys, 'argv', ['demo', '--check'])
    monkeypatch.setattr(demo.sys, 'platform', 'linux')
    monkeypatch.setattr(demo.shutil, 'which', lambda name: None if name == 'mnexec' else name)

    def missing_mininet(name):
        if name == 'mininet.net':
            raise ModuleNotFoundError('No module named mininet')

    monkeypatch.setattr(demo.importlib, 'import_module', missing_mininet)
    with pytest.raises(SystemExit) as error:
        demo.main()
    assert error.value.code == 2
    message = capsys.readouterr().err
    assert 'mnexec' in message
    assert 'mininet.net' in message
    assert 'setup_environment.sh --live' in message
