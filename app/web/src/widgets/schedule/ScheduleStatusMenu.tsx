import { useLayoutEffect, useState } from 'react';
import { WORK_DAY_STATUSES, type WorkDayStatus } from '@app/shared';
import { useClickOutside } from '@app/shared/ui';
import { clampMenuPosition } from './scheduleSelection';
import { WORK_SCHEDULE_COLORS, WORK_SCHEDULE_LABELS } from './schedulePresentation';

interface ScheduleStatusMenuProps {
  x: number;
  y: number;
  onSelect: (status: WorkDayStatus) => void;
  onClose: () => void;
  /** Если передан, в меню появится пункт «Очистить». */
  onClear?: () => void;
  /** Количество выделенных ячеек. */
  count?: number;
}

export function ScheduleStatusMenu({ x, y, onSelect, onClose, onClear, count }: ScheduleStatusMenuProps) {
  const ref = useClickOutside(true, onClose);
  const [pos, setPos] = useState({ left: x, top: y });

  useLayoutEffect(() => {
    const node = ref.current;
    if (!node) return;
    const { width, height } = node.getBoundingClientRect();
    setPos(clampMenuPosition(x, y, width, height));
  }, [x, y, ref]);

  return (
    <div ref={ref} className="schedule-status-menu" style={{ left: pos.left, top: pos.top }} role="menu" aria-label="Выбор статуса графика">
      {!!count && <div className="muted" style={{ padding: '4px 10px' }}>Выбрано дней: {count}</div>}
      {WORK_DAY_STATUSES.map((status) => (
        <button key={status} type="button" role="menuitem" className="schedule-status-menu-item" onClick={() => onSelect(status)}>
          <i className="schedule-status-swatch" style={{ background: WORK_SCHEDULE_COLORS[status] }} aria-hidden />
          {WORK_SCHEDULE_LABELS[status]}
        </button>
      ))}
      {onClear && (
        <button type="button" role="menuitem" className="schedule-status-menu-item" onClick={onClear}>
          <i className="schedule-status-swatch" style={{ border: '1px dashed var(--border)' }} aria-hidden />
          Очистить
        </button>
      )}
    </div>
  );
}
