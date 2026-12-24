import { useEffect, useRef, useState } from 'react';
import { Checkbox, SearchInput } from '@app/shared/ui';

interface Employee { id: number; fullName: string }

interface Props {
  employees: Employee[];
  /** null — показаны все */
  value: Set<number> | null;
  onApply: (value: Set<number> | null) => void;
}

const normalize = (text: string) => text.trim().toLocaleLowerCase('ru-RU').replaceAll('ё', 'е');

export function EmployeeFilter({ employees, value, onApply }: Props) {
  const [open, setOpen] = useState(false);
  const [query, setQuery] = useState('');
  const [draft, setDraft] = useState<Set<number>>(new Set());
  const root = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (!open) return;
    const onPointer = (event: Event) => {
      if (!root.current?.contains(event.target as Node)) setOpen(false);
    };
    const onKey = (event: KeyboardEvent) => { if (event.key === 'Escape') setOpen(false); };
    document.addEventListener('pointerdown', onPointer);
    document.addEventListener('keydown', onKey);
    return () => {
      document.removeEventListener('pointerdown', onPointer);
      document.removeEventListener('keydown', onKey);
    };
  }, [open]);

  const toggleOpen = () => {
    if (!open) {
      setDraft(new Set(value ?? []));
      setQuery('');
    }
    setOpen(!open);
  };

  const found = employees.filter((employee) => normalize(employee.fullName).includes(normalize(query)));

  const toggle = (id: number, checked: boolean) => setDraft((current) => {
    const next = new Set(current);
    if (checked) next.add(id); else next.delete(id);
    return next;
  });

  const apply = (next: Set<number> | null) => {
    onApply(next);
    setOpen(false);
  };

  return (
    <div ref={root} style={{ position: 'relative' }}>
      <button type="button" className="btn btn-outline" aria-expanded={open} disabled={!employees.length} onClick={toggleOpen}>
        Сотрудники: {value ? value.size : 'все'} ▾
      </button>
      {open && (
        <div
          className="panel pad stack"
          role="group"
          aria-label="Фильтр сотрудников"
          style={{ position: 'absolute', top: '100%', left: 0, zIndex: 30, width: 'min(340px, 90vw)' }}
        >
          <SearchInput value={query} onChange={setQuery} placeholder="Фамилия или имя" />
          <div className="stack" style={{ maxHeight: 280, overflowY: 'auto' }}>
            {found.map((employee) => (
              <Checkbox key={employee.id} label={employee.fullName} checked={draft.has(employee.id)} onChange={(checked) => toggle(employee.id, checked)} />
            ))}
            {!found.length && <span className="muted">Никого не найдено</span>}
          </div>
          <div className="row wrap">
            <button type="button" className="btn btn-primary" onClick={() => apply(draft.size ? new Set(draft) : null)}>
              Применить{draft.size ? ` (${draft.size})` : ''}
            </button>
            <button type="button" className="btn btn-outline" onClick={() => setDraft(new Set())}>Сбросить</button>
          </div>
        </div>
      )}
    </div>
  );
}
