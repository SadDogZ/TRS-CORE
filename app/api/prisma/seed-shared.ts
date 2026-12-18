import { prisma } from '../src/core/db.js';
import type { SystemRoleCode } from '@app/shared';

export const DEMO_PASSWORD = 'user12345';
export const ROTATION_TEMPLATE_NAME = 'Демо-график 14/14';

export const BASE_DEFS = [
  { code: 'NZV_BPO', name: 'Нижневартовск' },
  { code: 'ASTR_BPO', name: 'Астрахань' },
  { code: 'USI_BPO', name: 'Усинск' },
  { code: 'NUR_BPO', name: 'Новый Уренгой' },
  { code: 'YSH_BPO', name: 'Южно-Сахалинск' },
] as const;

export const DEMO_CUSTOMERS = BASE_DEFS.map((base, index) => ({
  code: `DEMO-CUSTOMER-${String(index + 1).padStart(2, '0')}`,
  name: `Демо-заказчик ${base.name}`,
  address: `Россия, ${base.name}`,
  baseCode: base.code,
}));

export const ALLOWED_POSITIONS = [
  'Менеджер БПО',
  'Координатор проекта',
  'Техник по бурению, категория 1',
  'Техник по бурению, категория 2',
  'Техник по бурению, категория 3',
  'Инженер по бурению, категория 1',
  'Инженер по бурению, категория 2',
  'Инженер по бурению, категория 3',
  'Инженер по бурению, без категории',
  'Руководитель группы',
  'Старший инженер по бурению',
  'Старший механик',
  'Механик',
  'Мастер цеха',
  'Слесарь, категория 1',
  'Слесарь, категория 2',
  'Слесарь, категория 3',
] as const;

export interface DemoEmployeeSpec {
  fullName: string;
  login: string;
  position: (typeof ALLOWED_POSITIONS)[number];
  orgRole: Exclude<SystemRoleCode, 'ADMIN'>;
  phone: string;
  email: string;
  track: 'TRS' | 'R_AND_M';
  baseCode?: (typeof BASE_DEFS)[number]['code'];
  supervisorLogin?: string;
  managerLogin?: string;
}

const STAFF_POSITIONS = [
  'Техник по бурению, категория 1',
  'Техник по бурению, категория 2',
  'Техник по бурению, категория 3',
  'Инженер по бурению, категория 1',
  'Инженер по бурению, категория 2',
  'Инженер по бурению, категория 3',
  'Инженер по бурению, без категории',
  'Руководитель группы',
  'Старший инженер по бурению',
] as const satisfies readonly DemoEmployeeSpec['position'][];

const nameFor = (baseName: string, roleName: string, index?: number) =>
  `${roleName} ${baseName}${index === undefined ? '' : ` ${index + 1}`}`;

function employee(
  baseCode: (typeof BASE_DEFS)[number]['code'],
  baseName: string,
  roleName: string,
  position: DemoEmployeeSpec['position'],
  orgRole: DemoEmployeeSpec['orgRole'],
  track: DemoEmployeeSpec['track'],
  options: Pick<DemoEmployeeSpec, 'supervisorLogin' | 'managerLogin'> & { index?: number } = {},
): DemoEmployeeSpec {
  const { index, ...relationships } = options;
  const login = `demo_${baseCode.toLowerCase()}_${roleName.toLowerCase().replace(/[^a-z0-9]+/g, '_')}${index === undefined ? '' : `_${index + 1}`}`;
  return {
    fullName: nameFor(baseName, roleName, index),
    login,
    position,
    orgRole,
    phone: `+7 (900) ${String(100 + BASE_DEFS.findIndex((base) => base.code === baseCode)).padStart(3, '0')}-${String(10 + (index ?? 0)).padStart(2, '0')}-${String(10 + (index ?? 0)).padStart(2, '0')}`,
    email: `${login}@trs-demo.example`,
    track,
    baseCode,
    ...relationships,
  };
}

export function buildDemoRoster(): DemoEmployeeSpec[] {
  const seniorLogin = 'demo_company_senior_mechanic';
  const roster: DemoEmployeeSpec[] = [{
    fullName: 'Старший механик демо-компании',
    login: seniorLogin,
    position: 'Старший механик',
    orgRole: 'SENIOR_MECHANIC',
    phone: '+7 (900) 100-00-01',
    email: 'demo_senior_mechanic@trs-demo.example',
    track: 'R_AND_M',
  }];

  for (const [baseIndex, base] of BASE_DEFS.entries()) {
    const managerLogin = `demo_${base.code.toLowerCase()}_manager`;
    const coordinatorLogin = `demo_${base.code.toLowerCase()}_coordinator`;
    const manager = employee(base.code, base.name, 'manager', 'Менеджер БПО', 'MANAGER', 'TRS');
    const coordinator = employee(base.code, base.name, 'coordinator', 'Координатор проекта', 'COORDINATOR', 'TRS', {
      supervisorLogin: managerLogin,
      managerLogin,
    });
    roster.push(manager, coordinator);

    // 24 field employees across five bases; the final base has one fewer.
    const employeeCount = baseIndex < 4 ? 5 : 4;
    for (let index = 0; index < employeeCount; index += 1) {
      const position = STAFF_POSITIONS[(baseIndex * 2 + index) % STAFF_POSITIONS.length]!;
      roster.push(employee(base.code, base.name, 'staff', position, 'EMPLOYEE', 'TRS', {
        index,
        supervisorLogin: coordinatorLogin,
        managerLogin,
      }));
    }

    const mechanicLogin = `demo_${base.code.toLowerCase()}_mechanic`;
    const foremanLogin = `demo_${base.code.toLowerCase()}_foreman`;
    roster.push(
      employee(base.code, base.name, 'mechanic', 'Механик', 'MECHANIC', 'R_AND_M', {
        supervisorLogin: seniorLogin,
        managerLogin,
      }),
      employee(base.code, base.name, 'foreman', 'Мастер цеха', 'SHOP_FOREMAN', 'R_AND_M', {
        supervisorLogin: mechanicLogin,
        managerLogin,
      }),
      employee(base.code, base.name, 'shop_staff', 'Слесарь, категория 1', 'SHOP_EMPLOYEE', 'R_AND_M', {
        supervisorLogin: foremanLogin,
        managerLogin,
      }),
    );
  }
  return roster;
}

export async function positionIdByName(positionName: DemoEmployeeSpec['position'], role: DemoEmployeeSpec['orgRole']) {
  const position = await prisma.position.findUnique({ where: { name: positionName }, include: { systemRole: true } });
  if (!position || position.isArchived || !position.systemRole.isActive || position.systemRole.code !== role) {
    throw new Error(`Активная должность «${positionName}» с ролью ${role} не найдена; сначала выполните npm run seed`);
  }
  return position.id;
}
