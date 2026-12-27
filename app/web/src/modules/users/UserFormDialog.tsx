import { useEffect, useState } from 'react';
import { DEFAULT_TEMP_PASSWORD, createUserSchema, updateUserSchema, type PositionDto, type UserDto } from '@app/shared';
import { api, errorMessage } from '../../core/api.ts';
import { useCurrentUser } from '../../core/auth.tsx';
import { Alert, Checkbox, Dialog, PasswordField, SelectField, TextField } from '@app/shared/ui';
import { invalidate, useAction, useQuery } from '../../core/data.ts';
import { useForm } from '../../core/form.ts';

export type UserDialogMode = 'create' | 'view' | 'edit';
type Track = 'TRS' | 'R_AND_M';
interface Base { id: number; name: string }
interface SystemRole { id: number; code: string; name: string; isActive: boolean }
interface AccountEmployee { id: number; assignments: Array<{ activeEmployeeId: number | null; positionId: number | null; baseId: number | null; supervisorEmployeeId: number | null; managerId: number | null; track: Track | 'UNASSIGNED'; startsAt: string }> }
interface EmployeeOption { id: number; user: { id: number; fullName: string; systemRoles: { systemRole: { code: string } }[] }; assignments: { baseId: number | null; track: Track | 'UNASSIGNED' }[] }
interface EmployeeAssignment { track: Track | 'UNASSIGNED'; baseId: number | null; supervisorEmployeeId: number | null; managerId?: number | null; positionId?: number | null; startsAt: string }
interface Props {
  open: boolean;
  mode: UserDialogMode;
  user?: UserDto;
  employeeId?: number;
  personnel?: boolean;
  allowEdit?: boolean;
  assignment?: EmployeeAssignment;
  onClose: () => void;
  onModeChange?: (mode: UserDialogMode) => void;
}

const empty = (user?: UserDto) => ({
  fullName: user?.fullName ?? '',
  login: user?.login ?? '',
  password: user ? '' : DEFAULT_TEMP_PASSWORD,
  positionId: user?.positionId ? String(user.positionId) : '',
  phone: user?.phone ?? '',
  email: user?.email ?? '',
  isActive: user?.isActive ?? true,
});

const today = () => new Date().toISOString().slice(0, 10);

export function UserFormDialog({ open, mode, user, employeeId, personnel = false, allowEdit = true, assignment, onClose, onModeChange }: Props) {
  const me = useCurrentUser();
  const isEdit = mode === 'edit';
  const isView = mode === 'view';
  const isSelf = user?.id === me.id;
  const isAdmin = me.systemRoles.includes('ADMIN');
  const form = useForm(empty(user));
  const { reset } = form;
  const positions = useQuery(open ? (personnel ? 'org:positions' : 'admin:positions:all') : null, () => api.get<PositionDto[]>(personnel ? '/org/positions' : '/admin/positions', personnel ? undefined : { archived: true }));
  const bases = useQuery(open && (personnel || (isAdmin && isEdit)) ? 'org:bases' : null, () => api.get<Base[]>('/org/bases'));
  const employees = useQuery(open && (personnel || (isAdmin && isEdit)) ? 'org:employees' : null, () => api.get<EmployeeOption[]>('/me/personnel'));
  const roles = useQuery(open && isAdmin ? 'admin:org:roles' : null, () => api.get<SystemRole[]>('/admin/org/roles'));
  const accountEmployee = useQuery(open && isAdmin && isEdit && !personnel && user ? `admin:user:${user.id}:employee` : null, () => api.get<AccountEmployee>(`/org/users/${user!.id}/employee`));
  const accountEmployeeId = employeeId ?? accountEmployee.data?.id;
  const accountAssignment = assignment ?? accountEmployee.data?.assignments.find((item) => item.activeEmployeeId !== null) ?? accountEmployee.data?.assignments[0];
  const [systemRoles, setSystemRoles] = useState<string[]>(user?.systemRoles ?? []);
  const [newPassword, setNewPassword] = useState('');
  const [activeTab, setActiveTab] = useState<'account' | 'personnel' | 'access'>('account');
  const [track, setTrack] = useState<Track>(assignment?.track === 'R_AND_M' ? 'R_AND_M' : 'TRS');
  const [baseId, setBaseId] = useState(assignment?.baseId ? String(assignment.baseId) : '');
  const [supervisorId, setSupervisorId] = useState(assignment?.supervisorEmployeeId ? String(assignment.supervisorEmployeeId) : '');
  const [managerId, setManagerId] = useState(assignment?.managerId ? String(assignment.managerId) : '');
  const [startsAt, setStartsAt] = useState(assignment?.startsAt?.slice(0, 10) ?? today());
  const positionOptions = (positions.data ?? []).filter((position) => !position.isArchived || position.id === user?.positionId);
  const selectedPosition = positionOptions.find((position) => String(position.id) === form.values.positionId);
  const roleCode = selectedPosition?.systemRole.code ?? '';
  const requiredSupervisor = roleCode === 'COORDINATOR' ? 'MANAGER' : roleCode === 'EMPLOYEE' ? 'COORDINATOR' : roleCode === 'MECHANIC' ? 'SENIOR_MECHANIC' : roleCode === 'SHOP_FOREMAN' ? 'MECHANIC' : roleCode === 'SHOP_EMPLOYEE' ? 'SHOP_FOREMAN' : '';
  const supervisors = (employees.data ?? []).filter((employee) => employee.user.systemRoles.some((grant) => grant.systemRole.code === requiredSupervisor) && (!baseId || employee.assignments[0]?.baseId === Number(baseId)) && (!track || employee.assignments[0]?.track === track));
  const managers = (employees.data ?? []).filter((employee) => employee.user.systemRoles.some((grant) => grant.systemRole.code === 'MANAGER') && (!baseId || employee.assignments[0]?.baseId === Number(baseId)));

  useEffect(() => {
    if (!open) return;
    reset(empty(user));
    setSystemRoles(user?.systemRoles ?? []);
    setNewPassword('');
    setActiveTab('account');
    const currentAssignment = assignment ?? accountEmployee.data?.assignments.find((item) => item.activeEmployeeId !== null) ?? accountEmployee.data?.assignments[0];
    setTrack(currentAssignment?.track === 'R_AND_M' ? 'R_AND_M' : 'TRS');
    setBaseId(currentAssignment?.baseId ? String(currentAssignment.baseId) : '');
    setSupervisorId(currentAssignment?.supervisorEmployeeId ? String(currentAssignment.supervisorEmployeeId) : '');
    if (currentAssignment?.managerId) {
      setManagerId(String(currentAssignment.managerId));
    } else if (!currentAssignment) {
      const ownManagerEmployee = (employees.data ?? []).find((employee) => employee.user.systemRoles.some((grant) => grant.systemRole.code === 'MANAGER') && employee.user.id === me.id);
      setManagerId(ownManagerEmployee ? String(ownManagerEmployee.id) : '');
    } else {
      setManagerId('');
    }
    setStartsAt(currentAssignment?.startsAt?.slice(0, 10) ?? today());
  }, [open, user, assignment, reset, employees.data, accountEmployee.data, me.id]);

  const save = useAction(async (data: unknown) => {
    if (isEdit) {
      const assignmentChanged = !!accountEmployeeId && !!accountAssignment && (
        (personnel && accountAssignment.track === 'UNASSIGNED') || (isAdmin && (
          accountAssignment.track === 'UNASSIGNED' || accountAssignment.track !== track ||
          accountAssignment.baseId !== (baseId ? Number(baseId) : null) ||
          accountAssignment.positionId !== (form.values.positionId ? Number(form.values.positionId) : null) ||
          accountAssignment.supervisorEmployeeId !== (supervisorId ? Number(supervisorId) : null)
        ))
      );
      const accountPayload = assignmentChanged && data && typeof data === 'object'
        ? Object.fromEntries(Object.entries(data).filter(([key]) => key !== 'positionId'))
        : data;
      const result = personnel && employeeId
        ? await api.patch(`/org/employees/${employeeId}/account`, accountPayload)
        : await api.patch(`/admin/users/${user!.id}`, accountPayload);
      if (isAdmin && newPassword.trim()) await api.post(`/admin/users/${user!.id}/reset-password`, { password: newPassword });
      if (assignmentChanged && accountEmployeeId) {
        await api.post(`/org/employees/${accountEmployeeId}/assignments`, {
          track,
          ...(baseId ? { baseId: Number(baseId) } : {}),
          positionId: Number(form.values.positionId),
          supervisorEmployeeId: supervisorId ? Number(supervisorId) : null,
          managerId: managerId ? Number(managerId) : null,
          startsAt,
          reason: 'Personnel assignment updated from employee account form',
        });
      } else if (isAdmin && accountEmployeeId && managerId && String(accountAssignment?.managerId ?? '') !== managerId) {
        await api.patch(`/org/employees/${accountEmployeeId}/manager`, { managerId: Number(managerId) });
      }
      const previousPositionRole = positions.data?.find((item) => item.id === user?.positionId)?.systemRole.code;
      const nextRoles = systemRoles.filter((code) => code !== previousPositionRole);
      if (selectedPosition && !nextRoles.includes(selectedPosition.systemRole.code)) nextRoles.push(selectedPosition.systemRole.code);
      if (isAdmin && nextRoles.slice().sort().join('|') !== [...(user?.systemRoles ?? [])].sort().join('|')) {
        await api.put(`/admin/org/users/${user!.id}/roles`, { roles: nextRoles });
      }
      const detailsPath = personnel && employeeId ? `/org/employees/${employeeId}/account` : `/admin/users/${user!.id}`;
      setNewPassword('');
      return api.get<{ user: UserDto }>(detailsPath).then((response) => response.user ?? result);
    }
    if (personnel) {
      return api.post(me.systemRoles.includes('ADMIN') ? '/admin/users/personnel' : '/org/employees/personnel', {
        user: data,
        assignment: {
          track,
          ...(baseId ? { baseId: Number(baseId) } : {}),
          positionId: Number(form.values.positionId),
          supervisorEmployeeId: supervisorId ? Number(supervisorId) : null,
          managerId: managerId ? Number(managerId) : null,
          startsAt,
        },
      });
    }
    return api.post('/admin/users', data);
  }, {
    onSuccess: () => {
      invalidate('admin');
      invalidate('org:');
      onClose();
    },
    onError: (error) => form.applyServerErrors(error),
  });

  const submit = () => {
    const { fullName, positionId, phone, email, isActive, login, password } = form.values;
    const payload = isEdit
      ? { fullName, ...(isAdmin ? { login } : {}), positionId: Number(positionId), phone, email, isActive }
      : { fullName, login, password, positionId: Number(positionId), phone, email };
    const valid = isEdit ? form.validate(updateUserSchema, payload) : form.validate(createUserSchema, payload);
    if (!valid) return;
    const requiresBase = roleCode !== 'SENIOR_MECHANIC';
    const assignmentRequired = (personnel && (!isEdit || accountAssignment?.track === 'UNASSIGNED')) || (
      isAdmin && isEdit && !!accountEmployeeId && !!accountAssignment && (
        accountAssignment.track === 'UNASSIGNED' || accountAssignment.track !== track ||
        accountAssignment.baseId !== (baseId ? Number(baseId) : null) ||
        accountAssignment.positionId !== (positionId ? Number(positionId) : null) ||
        accountAssignment.supervisorEmployeeId !== (supervisorId ? Number(supervisorId) : null)
      )
    );
    if (assignmentRequired && ((!baseId && requiresBase) || !startsAt || (requiredSupervisor && !supervisorId) || !managerId)) {
      setActiveTab('personnel');
      form.setErrors({ ...form.errors, positionId: 'Заполните должность, базу, дату и руководителя назначения' });
      return;
    }
    save.run(payload);
  };

  const hasFieldErrors = Object.values(form.errors).some(Boolean);
  const title = mode === 'create' ? 'Новый сотрудник' : mode === 'view' ? 'Карточка сотрудника' : 'Редактирование сотрудника';

  return (
    <Dialog open={open} wide title={title} onClose={onClose} onSubmit={isView ? undefined : submit}
      actions={isView ? <>{allowEdit && <button type="button" className="btn btn-primary" onClick={() => onModeChange?.('edit')}>Редактировать</button>}<button type="button" className="btn" onClick={onClose}>Закрыть</button></> : <><button type="button" className="btn" onClick={onClose}>Отмена</button><button type="submit" className="btn btn-primary" disabled={save.pending}>{isEdit ? 'Сохранить' : 'Создать'}</button></>}>
      {!isView && <div className="tabs" role="tablist" aria-label="Разделы формы сотрудника">
        <button type="button" role="tab" aria-selected={activeTab === 'account'} className={`tab${activeTab === 'account' ? ' active' : ''}`} onClick={() => setActiveTab('account')}>Учётная запись</button>
        {(personnel || (isAdmin && isEdit && !!accountEmployeeId)) && <button type="button" role="tab" aria-selected={activeTab === 'personnel'} className={`tab${activeTab === 'personnel' ? ' active' : ''}`} onClick={() => setActiveTab('personnel')}>Кадровые данные</button>}
        {isAdmin && isEdit && <button type="button" role="tab" aria-selected={activeTab === 'access'} className={`tab${activeTab === 'access' ? ' active' : ''}`} onClick={() => setActiveTab('access')}>Доступ</button>}
      </div>}

      {(isView || activeTab === 'account') && <section role="tabpanel" className="stack">
        <TextField label="ФИО *" disabled={isView} {...form.field('fullName')} />
        <div className="form-grid">
          <TextField label="Логин *" disabled={isView || (isEdit && !isAdmin)} {...form.field('login')} />
          {!isEdit && !isView && <PasswordField label="Временный пароль *" autoComplete="new-password" help="Сотрудник сменит пароль при первом входе" {...form.field('password')} />}
        </div>
        {!personnel && <SelectField label="\u0414\u043e\u043b\u0436\u043d\u043e\u0441\u0442\u044c *" disabled={isView} {...form.field('positionId')}>
          <option value="">\u0412\u044b\u0431\u0435\u0440\u0438\u0442\u0435 \u0434\u043e\u043b\u0436\u043d\u043e\u0441\u0442\u044c</option>
          {positionOptions.map((position) => <option key={position.id} value={position.id}>{position.name} / {position.systemRole.code}{position.isArchived ? ' (\u0432 \u0430\u0440\u0445\u0438\u0432\u0435)' : ''}</option>)}
        </SelectField>}
        {isAdmin && isEdit && <PasswordField label="Новый пароль (необязательно)" autoComplete="new-password" value={newPassword} onChange={(event) => setNewPassword(event.target.value)} help="При задании пароля потребуется смена при следующем входе." />}
        <div className="form-grid"><TextField label="Телефон" disabled={isView} {...form.field('phone')} /><TextField label="Email" type="email" disabled={isView} {...form.field('email')} /></div>
        {isEdit && <Checkbox label={form.values.isActive ? 'Активен' : 'Заблокирован'} checked={form.values.isActive} disabled={isSelf} onChange={(value) => form.set('isActive', value)} />}
        {isView && <div><div className="muted small">Статус</div><span className={`chip small ${form.values.isActive ? 'success' : 'danger'}`}>{form.values.isActive ? 'Активен' : 'Заблокирован'}</span></div>}
      </section>}

      {(personnel || (isAdmin && isEdit && !!accountEmployeeId)) && (isView || activeTab === 'personnel') && <section role="tabpanel" className="stack">
        <SelectField label="\u0414\u043e\u043b\u0436\u043d\u043e\u0441\u0442\u044c *" disabled={isView} {...form.field('positionId')}>
          <option value="">\u0412\u044b\u0431\u0435\u0440\u0438\u0442\u0435 \u0434\u043e\u043b\u0436\u043d\u043e\u0441\u0442\u044c</option>
          {positionOptions.map((position) => <option key={position.id} value={position.id}>{position.name} / {position.systemRole.code}{position.isArchived ? ' (\u0432 \u0430\u0440\u0445\u0438\u0432\u0435)' : ''}</option>)}
        </SelectField>
        {selectedPosition && <p className="muted small">Системная роль по должности: {selectedPosition.systemRole.name} ({selectedPosition.systemRole.code})</p>}
        {!isView && <div className="form-grid">
          <SelectField label="Направление *" disabled={!!accountAssignment && accountAssignment.track !== 'UNASSIGNED' && !isAdmin} value={track} onChange={(event) => { setTrack(event.target.value as Track); setSupervisorId(''); }}><option value="TRS">Полевой персонал</option><option value="R_AND_M">Цеховой персонал R&amp;M</option></SelectField>
          <SelectField label="База *" disabled={!!accountAssignment && accountAssignment.track !== 'UNASSIGNED' && !isAdmin} value={baseId} onChange={(event) => { setBaseId(event.target.value); setSupervisorId(''); }}><option value="">Выберите базу</option>{(bases.data ?? []).map((base) => <option key={base.id} value={base.id}>{base.name}</option>)}</SelectField>
          {requiredSupervisor && <SelectField label="Непосредственный руководитель *" disabled={!!accountAssignment && accountAssignment.track !== 'UNASSIGNED' && !isAdmin} value={supervisorId} onChange={(event) => setSupervisorId(event.target.value)}><option value="">Выберите руководителя</option>{supervisors.map((employee) => <option key={employee.id} value={employee.id}>{employee.user.fullName}</option>)}</SelectField>}
          <SelectField label="Ответственный менеджер *" value={managerId} onChange={(event) => setManagerId(event.target.value)}><option value="">Выберите менеджера</option>{managers.map((employee) => <option key={employee.id} value={employee.id}>{employee.user.fullName}</option>)}</SelectField>
          <TextField label="Дата начала назначения *" disabled={!!accountAssignment && accountAssignment.track !== 'UNASSIGNED' && !isAdmin} type="date" value={startsAt} onChange={(event) => setStartsAt(event.target.value)} />
        </div>}
        {isView && <p className="muted small">Направление: {accountAssignment?.track ?? 'не назначено'} ? база ID {accountAssignment?.baseId ?? 'не задана'} ? менеджер ID {accountAssignment?.managerId ?? 'не задан'}.</p>}
        {isEdit && !isView && <p className="muted small">Изменение кадровых условий оформляется переводом с сохранением истории.</p>}
      </section>}

      {isAdmin && isEdit && activeTab === 'access' && <section role="tabpanel" className="stack">
        <h3 className="section-title">Системные роли</h3>
        <p className="muted small">Роль должности обязательна и синхронизируется с должностью; дополнительные роли можно изменить здесь.</p>
        {(roles.data ?? []).filter((role) => role.isActive).map((role) => {
          const required = role.code === selectedPosition?.systemRole.code;
          return <Checkbox key={role.id} label={`${role.name} (${role.code})`} checked={systemRoles.includes(role.code) || required} disabled={required || (role.code === 'ADMIN' && user?.systemRoles.includes('ADMIN'))} onChange={(checked) => setSystemRoles((current) => checked ? [...new Set([...current, role.code])] : current.filter((code) => code !== role.code))} />;
        })}
      </section>}
      {save.error && !hasFieldErrors ? <Alert>{errorMessage(save.error)}</Alert> : null}
    </Dialog>
  );
}
