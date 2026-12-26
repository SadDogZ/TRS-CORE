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

describe('AnnualSchedulePage interaction', { timeout: 20_000 }, () => {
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

  it('filters rows only after the apply button', async () => {
    setup();
    render(<AnnualSchedulePage />);
    await screen.findByRole('button', { name: 'Employee' });

    fireEvent.click(screen.getByRole('button', { name: /Сотрудники: все/ }));
    const panel = screen.getByRole('group', { name: 'Фильтр сотрудников' });
    fireEvent.change(within(panel).getByPlaceholderText('Фамилия или имя'), { target: { value: 'other' } });
    expect(screen.getByRole('button', { name: 'Employee' })).toBeTruthy();
    fireEvent.click(within(panel).getByLabelText('Other employee'));
    expect(screen.getByRole('button', { name: 'Employee' })).toBeTruthy();
    fireEvent.click(within(panel).getByRole('button', { name: /Применить/ }));
    expect(screen.queryByRole('button', { name: 'Employee' })).toBeNull();

    fireEvent.click(screen.getByRole('button', { name: /Сотрудники: 1/ }));
    fireEvent.click(screen.getByRole('button', { name: 'Сбросить' }));
    fireEvent.click(screen.getByRole('button', { name: 'Применить' }));
    expect(screen.getByRole('button', { name: 'Employee' })).toBeTruthy();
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

  it('selects the employee by dragging, shows the day count and clears a saved day', async () => {
    setup();
    vi.mocked(api.delete).mockResolvedValue({} as never);
    render(<AnnualSchedulePage />);

    const employee = await screen.findByRole('button', { name: 'Employee' });
    const first = screen.getByRole('button', { name: new RegExp(`^Employee, .*${year}-01-02`) });
    const last = screen.getByRole('button', { name: new RegExp(`^Employee, .*${year}-01-03`) });
    fireEvent.pointerDown(first, { button: 0, clientX: 40, clientY: 60 });
    expect(employee.closest('th')?.className).toContain('selected-editor');
    fireEvent.pointerMove(last, { buttons: 1 });
    expect(screen.getByText('2 дн.')).toBeTruthy();
    fireEvent.pointerUp(last);
    expect(screen.queryByText('2 дн.')).toBeNull();

    fireEvent.click(screen.getByRole('menuitem', { name: 'Очистить' }));
    expect(screen.getByText('Изменено: 1')).toBeTruthy();
    fireEvent.click(screen.getByRole('button', { name: 'Сохранить' }));
    await waitFor(() => expect(api.delete).toHaveBeenCalledWith('/me/work-schedule/intervals/5', { startDate: `${year}-01-02`, endDate: `${year}-01-02` }));
    expect(api.put).not.toHaveBeenCalled();
  });
});
