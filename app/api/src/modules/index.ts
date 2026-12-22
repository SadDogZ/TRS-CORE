import type { AppModule } from '../core/module.js';
import { authModule } from './auth/index.js';
import { usersModule } from './users/index.js';
import { credentialsModule } from './credentials/index.js';
import { catalogModule } from './catalog/index.js';
import { positionsModule } from './positions/index.js';
import { notificationsModule } from './notifications/index.js';
import { messagesModule } from './messages/index.js';
import { dashboardModule } from './dashboard/index.js';
import { overviewModule } from './overview/index.js';
import { auditModule } from './audit/index.js';
import { radarCardsModule } from './radarCards/index.js';
import { ifoModule } from './ifo/index.js';
import { workScheduleModule } from './workSchedule/index.js';
import { organizationModule } from './organization/index.js';
import { teamWorkScheduleModule } from './workSchedule/team.js';
import { plannedWorkModule } from './plannedWork/index.js';
import { workspaceModule } from './workspace/index.js';

export const modules: AppModule[] = [
    authModule, 
    usersModule, 
    credentialsModule, 
    catalogModule, 
    positionsModule, 
    notificationsModule, 
    messagesModule, 
    dashboardModule, 
    overviewModule, 
    auditModule, 
    radarCardsModule, 
    ifoModule, 
    workScheduleModule, 
    organizationModule, 
    teamWorkScheduleModule, 
    plannedWorkModule, 
    workspaceModule];

