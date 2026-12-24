import { memo, useCallback, useEffect, useMemo, useRef, useState, type KeyboardEvent as ReactKeyboardEvent, type PointerEvent } from 'react';
import type { WorkDayStatus, WorkScheduleAnnualIntervalsDto, WorkScheduleAnnualIntervalRowDto } from '@app/shared';
import { expandScheduleIntervals, groupScheduleDays } from '@app/shared';
import { api } from '../../core/api.ts';
import { useCurrentUser } from '../../core/auth.tsx';
import { invalidate, useAction, useQuery } from '../../core/data.ts';
import { useRouter } from '../../core/router.tsx';
import { Alert, Checkbox, Dialog, SearchInput, TextField } from '@app/shared/ui';
import { ScheduleControlPanel, ScheduleStatusMenu, getScheduleDates, getScheduleMonthName, WORK_SCHEDULE_CODES, WORK_SCHEDULE_COLORS } from '../../widgets/schedule';

const holidays = new Set(['01-01', '01-02', '01-03', '01-04', '01-05', '01-06', '01-07', '01-08', '02-23', '03-08', '05-01', '05-09', '06-12', '11-04']);
const weekend = (date: string) => [0, 6].includes(new Date(`${date}T00:00:00Z`).getUTCDay());
const weekday = (date: string) => new Intl.DateTimeFormat('ru-RU', { weekday: 'short', timeZone: 'UTC' }).format(new Date(`${date}T00:00:00Z`));
const EMPTY_SELECTION: string[] = [];
type UserScheduleDrafts = Map<number, Map<string, WorkDayStatus>>;

interface AnnualScheduleRowProps {
  row: WorkScheduleAnnualIntervalRowDto;
  dates: string[];
  saved: Map<string, WorkDayStatus>;
  draft?: Map<string, WorkDayStatus>;
  selectedDates: string[];
  active: boolean;
  canEdit: boolean;
  onChooseEmployee: (userId: number) => void;
  onRangeComplete: (userId: number, dates: string[], x: number, y: number) => void;
  onNavigate: (userId: number) => void;
}

const AnnualScheduleRow = memo(function AnnualScheduleRow({
  row, dates, saved, draft, selectedDates, active, canEdit,
  onChooseEmployee, onRangeComplete, onNavigate,
}: AnnualScheduleRowProps) {
  const [previewDates, setPreviewDates] = useState<string[]>(EMPTY_SELECTION);
  const previewRef = useRef<string[]>(EMPTY_SELECTION);
  const anchorRef = useRef<string | null>(null);
  const draggingRef = useRef(false);
  const completeRef = useRef(onRangeComplete);
  completeRef.current = onRangeComplete;

  const updateLocalPreview = (range: string[]) => {
    previewRef.current = range;
    setPreviewDates(range);
  };

  const finishRange = useCallback((event: Event) => {
    if (!draggingRef.current) return;
    draggingRef.current = false;
    const range = previewRef.current;
    previewRef.current = EMPTY_SELECTION;
    setPreviewDates(EMPTY_SELECTION);
    anchorRef.current = null;
    const pointerEvent = event as globalThis.PointerEvent;
    if (range.length) completeRef.current(row.user.id, range, pointerEvent.clientX ?? 0, pointerEvent.clientY ?? 0);
  }, [row.user.id]);

  useEffect(() => {
    if (!active || !canEdit) return;
    window.addEventListener('pointerup', finishRange);
    window.addEventListener('pointercancel', finishRange);
    return () => {
      window.removeEventListener('pointerup', finishRange);
      window.removeEventListener('pointercancel', finishRange);
      draggingRef.current = false;
      anchorRef.current = null;
      previewRef.current = EMPTY_SELECTION;
    };
  }, [active, canEdit, finishRange]);

  const startRange = (date: string, event: PointerEvent<HTMLTableCellElement>) => {
    if (!active || !canEdit || (event.button !== 0 && event.button !== undefined)) return;
    event.preventDefault();
    draggingRef.current = true;
    anchorRef.current = date;
    updateLocalPreview([date]);
  };

  const previewDate = (date: string) => {
    if (!draggingRef.current || !anchorRef.current) return;
    const anchorIndex = dates.indexOf(anchorRef.current);
    const dateIndex = dates.indexOf(date);
    if (anchorIndex < 0 || dateIndex < 0) return;
    updateLocalPreview(dates.slice(Math.min(anchorIndex, dateIndex), Math.max(anchorIndex, dateIndex) + 1));
  };

  const onRowPointerMove = (event: PointerEvent<HTMLTableRowElement>) => {
    if (!draggingRef.current) return;
    const target = event.target instanceof Element ? event.target : null;
    const date = target?.closest('[data-schedule-date]')?.getAttribute('data-schedule-date');
    if (date) previewDate(date);
  };

  const selectWithKeyboard = (date: string, event: ReactKeyboardEvent<HTMLTableCellElement>) => {
    if (event.key !== 'Enter' && event.key !== ' ') return;
    event.preventDefault();
    const rect = event.currentTarget.getBoundingClientRect();
    completeRef.current(row.user.id, [date], rect.left, rect.bottom);
  };

  const shownSelection = draggingRef.current ? previewDates : selectedDates;
  return (
    <tr
      className={`${active ? 'annual-schedule-row active-editor' : 'annual-schedule-row'}${draggingRef.current ? ' selecting-range' : ''}`}
      onPointerMove={active && canEdit ? onRowPointerMove : undefined}
    >
      <th className={`annual-name annual-person${active ? ' selected-editor' : ''}`} aria-current={active ? 'true' : undefined} title={canEdit ? 'Выбрать сотрудника для редактирования' : 'Открыть календарь сотрудника'}>
        <button type="button" className="annual-person-select" onClick={() => canEdit ? onChooseEmployee(row.user.id) : onNavigate(row.user.id)}>{row.user.fullName}</button>
      </th>
      {dates.map((date) => {
        const status = draft?.get(date) ?? saved.get(date);
        const month = Number(date.slice(5, 7)) - 1;
        const selected = shownSelection.includes(date);
        const edited = draft?.has(date) && draft.get(date) !== saved.get(date);
        return (
          <td
            data-schedule-date={date}
            key={date}
            className={`annual-day-cell month-${month % 2}${holidays.has(date.slice(5)) ? ' holiday' : ''}${weekend(date) ? ' weekend' : ''}${canEdit ? ' editable' : ''}${active && canEdit ? ' row-editor-active' : ''}${selected ? ' range-selected' : ''}${edited ? ' draft-edited' : ''}`}
            style={{ background: selected ? undefined : status ? WORK_SCHEDULE_COLORS[status] : undefined, color: selected ? undefined : status && status !== 'TRAVEL' ? '#fff' : 'var(--text)' }}
            title={`${date}: ${status ? WORK_SCHEDULE_CODES[status] : 'Не задано'}`}
            role={canEdit ? 'button' : undefined}
            tabIndex={canEdit ? 0 : undefined}
            aria-label={canEdit ? `${row.user.fullName}, ${date}, ${status ? WORK_SCHEDULE_CODES[status] : 'Не задано'}` : undefined}
            aria-selected={selected}
            onPointerDown={canEdit && active ? (event) => startRange(date, event) : undefined}
            onPointerEnter={canEdit && active ? () => previewDate(date) : undefined}
            onKeyDown={canEdit && active ? (event) => selectWithKeyboard(date, event) : undefined}
          >{status ? WORK_SCHEDULE_CODES[status] : ''}</td>
        );
      })}
    </tr>
  );
});

export function AnnualSchedulePage() {
  const me = useCurrentUser();
  const companyWide = me.systemRoles.includes('ADMIN');
  const canEdit = me.systemRoles.some((role) => ['ADMIN', 'MANAGER', 'COORDINATOR'].includes(role));
  const { navigate } = useRouter();
  const [year, setYear] = useState(new Date().getFullYear());
  const [collapsed, setCollapsed] = useState(false);
  const [drafts, setDrafts] = useState<UserScheduleDrafts>(() => new Map());
  const [selectedEmployee, setSelectedEmployee] = useState<number | null>(null);
  const [selectedDates, setSelectedDates] = useState<string[]>(EMPTY_SELECTION);
  const [employeeFilterQuery, setEmployeeFilterQuery] = useState('');
  const [visibleEmployeeIds, setVisibleEmployeeIds] = useState<Set<number> | null>(null);
  const [filterDialogOpen, setFilterDialogOpen] = useState(false);
  const [filterDraftIds, setFilterDraftIds] = useState<Set<number>>(new Set());
  const [menu, setMenu] = useState<{ x: number; y: number } | null>(null);
  const scrollHost = useRef<HTMLDivElement>(null);
  const scrollBar = useRef<HTMLDivElement>(null);
  const scrollTrack = useRef<HTMLDivElement>(null);
  const schedulePath = '/me/work-schedule/annual/intervals';
  const { data, error, loading } = useQuery(`schedule:annual:${year}`, () => api.get<WorkScheduleAnnualIntervalsDto>(schedulePath, { year }));

  const savedByUser = useMemo(() => new Map((data?.rows ?? []).map((row) => [row.user.id, expandScheduleIntervals(row.intervals, `${year}-01-01`, `${year}-12-31`)])), [data, year]);
  const dates = useMemo(() => getScheduleDates(year), [year]);
  const months = useMemo(
    () => Array.from({ length: 12 }, (_, month) => dates.filter((date) => new Date(`${date}T00:00:00Z`).getUTCMonth() === month)),
    [dates],
  );
  const dirtyCount = useMemo(() => {
    let count = 0;
    for (const [userId, changes] of drafts) for (const [date, status] of changes) if (savedByUser.get(userId)?.get(date) !== status) count += 1;
    return count;
  }, [drafts, savedByUser]);
  const filteredRows = useMemo(() => {
    const query = employeeFilterQuery.trim().toLocaleLowerCase('ru-RU');
    return (data?.rows ?? []).filter((row) =>
      (!visibleEmployeeIds || visibleEmployeeIds.has(row.user.id)) &&
      (!query || row.user.fullName.toLocaleLowerCase('ru-RU').includes(query)),
    );
  }, [data, employeeFilterQuery, visibleEmployeeIds]);
  const clearMenu = useCallback(() => setMenu(null), []);

  const save = useAction(async () => {
    const changedDays = [...drafts].flatMap(([userId, changes]) => [...changes].flatMap(([date, status]) => savedByUser.get(userId)?.get(date) === status ? [] : [{ userId, date, status }]));
    for (const interval of groupScheduleDays(changedDays)) {
      await api.put(`/me/work-schedule/intervals/${interval.userId}`, { startDate: interval.startDate, endDate: interval.endDate, status: interval.status });
    }
    setDrafts(new Map());
    clearMenu();
    invalidate('schedule');
  });

  useEffect(() => {
    const viewport = scrollHost.current;
    const bar = scrollBar.current;
    const track = scrollTrack.current;
    if (!viewport || !bar || !track) return;
    const syncWidth = () => { track.style.width = `${viewport.scrollWidth}px`; };
    const fromViewport = () => { bar.scrollLeft = viewport.scrollLeft; };
    const fromBar = () => { viewport.scrollLeft = bar.scrollLeft; };
    syncWidth();
    viewport.addEventListener('scroll', fromViewport);
    bar.addEventListener('scroll', fromBar);
    const observer = typeof ResizeObserver === 'undefined' ? null : new ResizeObserver(syncWidth);
    observer?.observe(viewport);
    const table = viewport.querySelector('table');
    if (table) observer?.observe(table);
    return () => { viewport.removeEventListener('scroll', fromViewport); bar.removeEventListener('scroll', fromBar); observer?.disconnect(); };
  }, [data, year, loading]);

  const chooseEmployee = useCallback((userId: number) => {
    setSelectedEmployee((current) => current === userId ? null : userId);
    clearMenu();
  }, [clearMenu]);
  const navigateToEmployeeCalendar = useCallback((userId: number) => navigate(`/me/work-schedule/calendar?userId=${userId}`), [navigate]);
  const onRangeComplete = useCallback((userId: number, range: string[], x: number, y: number) => {
    setSelectedEmployee(userId);
    setSelectedDates(range);
    setMenu({ x, y });
  }, []);

  return <>
    <ScheduleControlPanel title={companyWide ? 'Общий график сотрудников' : 'Общий график команды'} subtitle={canEdit ? 'Выберите сотрудников фильтром, выберите ФИО и протяните диапазон в его строке.' : 'Ваш график за выбранный год'} collapsed={collapsed} onToggle={() => setCollapsed((value) => !value)} headerActions={canEdit && <>
      {dirtyCount > 0 && <span className="chip primary" aria-live="polite">Изменено: {dirtyCount}</span>}
      <button type="button" className={`btn btn-primary schedule-save-button${save.pending ? ' is-saving' : ''}`} disabled={!dirtyCount || save.pending} onClick={() => save.run()} aria-busy={save.pending}>
        {save.pending && <span className="schedule-save-progress" aria-hidden="true"><span /></span>}{save.pending ? 'Сохранение…' : 'Сохранить'}
      </button>
      {!!dirtyCount && <button type="button" className="btn btn-outline" disabled={save.pending} onClick={() => { setDrafts(new Map()); clearMenu(); }}>Отменить</button>}
    </>}>
      <div className="row mb">
        <TextField label="Год" type="number" value={year} onChange={(event) => { setYear(Number(event.target.value)); setDrafts(new Map()); clearMenu(); }} />
      </div>
      <div className="row wrap mb schedule-employee-filter">
        <span className="chip">{visibleEmployeeIds === null ? 'Показаны все сотрудники' : `Выбрано сотрудников: ${visibleEmployeeIds.size}`}</span>
        <button type="button" className="btn btn-outline" disabled={!data?.rows.length} onClick={() => {
          setFilterDraftIds(new Set(visibleEmployeeIds ?? []));
          setEmployeeFilterQuery('');
          setFilterDialogOpen(true);
        }}>Фильтр сотрудников</button>
        {visibleEmployeeIds !== null && <button type="button" className="btn btn-outline" onClick={() => setVisibleEmployeeIds(null)}>Показать всех</button>}
      </div>
      {!!save.error && <Alert>{String(save.error)}</Alert>}
    </ScheduleControlPanel>
    <Dialog
      open={filterDialogOpen}
      title="Выбор сотрудников для таблицы"
      wide
      onClose={() => setFilterDialogOpen(false)}
      actions={<>
        <button type="button" className="btn btn-outline" onClick={() => { setVisibleEmployeeIds(null); setFilterDialogOpen(false); }}>Показать всех</button>
        <button type="button" className="btn btn-outline" onClick={() => setFilterDraftIds(new Set())}>Снять все отметки</button>
        <button type="button" className="btn" onClick={() => setFilterDialogOpen(false)}>Отмена</button>
        <button type="button" className="btn btn-primary" onClick={() => { setVisibleEmployeeIds(new Set(filterDraftIds)); setFilterDialogOpen(false); }}>Применить</button>
      </>}
    >
      <SearchInput value={employeeFilterQuery} onChange={setEmployeeFilterQuery} placeholder="Найти сотрудника по имени" />
      <div className="schedule-employee-filter-list" role="group" aria-label="Сотрудники">
        {(data?.rows ?? []).filter((row) => !employeeFilterQuery.trim() || row.user.fullName.toLocaleLowerCase('ru-RU').includes(employeeFilterQuery.trim().toLocaleLowerCase('ru-RU'))).map((row) => (
          <Checkbox key={row.user.id} label={row.user.fullName} checked={filterDraftIds.has(row.user.id)} onChange={(checked) => {
            setFilterDraftIds((current) => {
              const next = new Set(current);
              if (checked) next.add(row.user.id);
              else next.delete(row.user.id);
              return next;
            });
          }} />
        ))}
      </div>
    </Dialog>
    {error && <Alert>{error}</Alert>}
    <div className="annual-schedule-scroll-host">
      <div ref={scrollBar} className="annual-schedule-scrollbar" role="scrollbar" aria-label="Горизонтальная прокрутка общего графика" aria-controls="annual-schedule-table" tabIndex={0}><div ref={scrollTrack} className="annual-schedule-scrollbar-track" /></div>
      <div ref={scrollHost} className="annual-schedule-wrap" aria-busy={loading}>
        {loading && <div className="schedule-loading-overlay" role="status" aria-label="Загрузка графика"><div className="schedule-loading-bar"><span /></div></div>}
        {!loading && data && <table id="annual-schedule-table" className="annual-schedule">
          <thead>
            <tr><th className="annual-name" rowSpan={3}>ФИО</th>{months.map((month, index) => <th className={`annual-month month-${index % 2}`} key={index} colSpan={month.length}>{getScheduleMonthName(index)}</th>)}</tr>
            <tr>{months.flatMap((month, index) => month.map((date) => <th className={`annual-day-head month-${index % 2}`} key={`weekday-${date}`}>{weekday(date)}</th>))}</tr>
            <tr>{months.flatMap((month, index) => month.map((date) => <th className={`annual-day-head month-${index % 2}${holidays.has(date.slice(5)) ? ' holiday' : ''}${weekend(date) ? ' weekend' : ''}`} key={date}>{Number(date.slice(8, 10))}</th>))}</tr>
          </thead>
          <tbody>{filteredRows.map((row) => <AnnualScheduleRow key={row.user.id} row={row} dates={dates} saved={savedByUser.get(row.user.id) ?? new Map<string, WorkDayStatus>()} draft={drafts.get(row.user.id)} selectedDates={selectedEmployee === row.user.id ? selectedDates : EMPTY_SELECTION} active={selectedEmployee === row.user.id} canEdit={canEdit} onChooseEmployee={chooseEmployee} onRangeComplete={onRangeComplete} onNavigate={navigateToEmployeeCalendar} />)}</tbody>
        </table>}
      </div>
    </div>
    {menu && canEdit && selectedEmployee !== null && <ScheduleStatusMenu x={menu.x} y={menu.y} onClose={clearMenu} onSelect={(status) => {
      const userId = selectedEmployee;
      setDrafts((current) => {
        const next = new Map(current);
        const userDraft = new Map(current.get(userId) ?? []);
        const saved = savedByUser.get(userId);
        for (const date of selectedDates) {
          if (saved?.get(date) === status) userDraft.delete(date); else userDraft.set(date, status);
        }
        if (userDraft.size) next.set(userId, userDraft); else next.delete(userId);
        return next;
      });
      clearMenu();
    }} />}
  </>;
}
