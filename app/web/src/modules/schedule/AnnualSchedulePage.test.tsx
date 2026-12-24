import { afterEach, describe, expect, it, vi } from 'vitest';
import { cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react';
import { AnnualSchedulePage } from './AnnualSchedulePage.tsx';
import { useCurrentUser } from '../../core/auth.tsx';
import { api } from '../../core/api.ts';

vi.mock('../../core/auth.tsx', () => ({ useCurrentUser: vi.fn() }));
vi.mock('../../core/router.tsx', () => ({
  useRouter: () => ({ search: new URLSearchParams(), navigate: vi.fn() }),
}));
vi.mock('../../core/api.ts', () => ({
  api: { get: vi.fn(), post: vi.fn(), patch: vi.fn(), put: vi.fn(), delete: vi.fn() },
  errorMessage: (error: unknown) => String(error),
}));
vi.mock('../../core/i18n.tsx', () => ({
  useLanguage: () => ({ language: 'ru' }),
}));

const year = new Date().getFullYear();
const annualData = {
  year,
  rows: [
    { user: { id: 5, fullName: 'Employee' }, intervals: [{ userId: 5, startDate: `${year}-01-02`, endDate: `${year}-01-02`, status: 'WORK' }] },
    { user: { id: 6, fullName: 'Other employee' }, intervals: [] },
  ],
};

function setup() {
  vi.mocked(useCurrentUser).mockReturnValue({
    id: 1,
    fullName: 'Manager',
    login: 'manager',
    systemRoles: ['MANAGER'],
    positionId: null,
    position: null,
    phone: null,
    email: null,
    photoMime: null,
    photoFile: null,
    isActive: true,
    mustChangePassword: false,
    uiSettings: {},
    createdAt: '2026-01-01T00:00:00.000Z',
  } as ReturnType<typeof useCurrentUser>);
  vi.mocked(api.get).mockResolvedValue(annualData as never);
}

afterEach(() => {
  cleanup();
  vi.clearAllMocks();
});

describe('AnnualSchedulePage interaction', () => {
  it('shows a centered progress bar while annual data is loading', async () => {
    setup();
    let resolveData!: (value: typeof annualData) => void;
    vi.mocked(api.get).mockImplementation(() => new Promise((resolve) => { resolveData = resolve; }) as never);
    render(<AnnualSchedulePage />);

    expect(screen.getByRole('status', { name: 'Загрузка графика' })).toBeTruthy();
    resolveData(annualData);
    expect(await screen.findByRole('button', { name: new RegExp(`Employee, .*${year}-01-02`) })).toBeTruthy();
    expect(screen.queryByRole('status', { name: 'Загрузка графика' })).toBeNull();
  });

  it('opens employee filter dialog, applies selected employees, and restores all rows', async () => {
    setup();
    render(<AnnualSchedulePage />);

    expect(await screen.findByRole('button', { name: 'Employee' })).toBeTruthy();
    expect(screen.getByRole('button', { name: 'Other employee' })).toBeTruthy();
    fireEvent.click(screen.getByRole('button', { name: 'Фильтр сотрудников' }));
    const filterDialog = screen.getByRole('dialog', { name: 'Выбор сотрудников для таблицы' });
    fireEvent.click(within(filterDialog).getByLabelText('Other employee'));
    fireEvent.click(within(filterDialog).getByRole('button', { name: 'Применить' }));
    expect(screen.queryByRole('button', { name: 'Employee' })).toBeNull();
    expect(screen.getByRole('button', { name: 'Other employee' })).toBeTruthy();

    fireEvent.click(screen.getByRole('button', { name: 'Фильтр сотрудников' }));
    const allDialog = screen.getByRole('dialog', { name: 'Выбор сотрудников для таблицы' });
    fireEvent.click(within(allDialog).getByRole('button', { name: 'Показать всех' }));
    expect(screen.getByRole('button', { name: 'Employee' })).toBeTruthy();
    expect(screen.getByRole('button', { name: 'Other employee' })).toBeTruthy();
  });

  it('selects one employee, previews a turquoise range locally, and saves one interval', async () => {
    setup();
    vi.mocked(api.put).mockResolvedValue({} as never);
    render(<AnnualSchedulePage />);

    const employee = await screen.findByRole('button', { name: 'Employee' });
    fireEvent.click(employee);
    expect(employee.closest('th')?.className).toContain('selected-editor');

    const otherEmployee = screen.getByRole('button', { name: 'Other employee' });
    expect(otherEmployee.closest('th')?.className).not.toContain('selected-editor');
    const otherCell = screen.getByRole('button', { name: new RegExp(`Other employee, .*${year}-01-04`) });
    const first = screen.getByRole('button', { name: new RegExp(`Employee, .*${year}-01-03`) });
    const middle = screen.getByRole('button', { name: new RegExp(`Employee, .*${year}-01-04`) });
    const last = screen.getByRole('button', { name: new RegExp(`Employee, .*${year}-01-05`) });
    const beforeDragClass = otherEmployee.closest('tr')?.className;

    fireEvent.pointerDown(first, { button: 0, pointerId: 1, clientX: 40, clientY: 60 });
    fireEvent.pointerMove(middle, { buttons: 1, pointerId: 1, clientX: 60, clientY: 60 });
    fireEvent.pointerMove(last, { buttons: 1, pointerId: 1, clientX: 80, clientY: 60 });
    expect(first.className).toContain('range-selected');
    expect(middle.className).toContain('range-selected');
    expect(last.className).toContain('range-selected');
    expect(otherCell.className).not.toContain('range-selected');
    expect(api.put).not.toHaveBeenCalled();

    fireEvent.pointerUp(last, { pointerId: 1, clientX: 80, clientY: 60 });
    const menu = await screen.findByRole('menu', { name: 'Выбор статуса графика' });
    const vacation = within(menu).getByRole('menuitem', { name: 'Отпуск' });
    fireEvent.click(vacation);
    expect(api.put).not.toHaveBeenCalled();
    for (const cell of [first, middle, last]) expect(cell.className).toContain('draft-edited');

    fireEvent.click(screen.getByRole('button', { name: 'Сохранить' }));
    await waitFor(() => expect(api.put).toHaveBeenCalledTimes(1));
    expect(api.put).toHaveBeenCalledWith(`/me/work-schedule/intervals/5`, {
      startDate: `${year}-01-03`,
      endDate: `${year}-01-05`,
      status: 'VACATION',
    });
  });
});
