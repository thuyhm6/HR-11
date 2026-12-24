import { CommonModule } from '@angular/common';
import { Component, OnInit, computed, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzMessageService } from 'ng-zorro-antd/message';
import * as XLSX from 'xlsx';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { EssViewEmpEduService } from './ess-view-emp-edu.service';
import { EssEmpEduEmployee, EssEmpEduTraining } from './ess-view-emp-edu.model';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
const I18N_KEYS = [
  'ess.empEdu.title', 'ess.empEdu.courseNumber', 'ess.empEdu.courseName', 'ess.empEdu.trainType',
  'ess.empEdu.period', 'ess.empEdu.duration', 'ess.empEdu.totalCourse', 'ess.empEdu.keywordPlaceholder',
  'ess.empEdu.unit.hour', 'ess.empEdu.unit.day', 'ess.empEdu.unit.month',
  'common.stt', 'common.empId', 'common.empName', 'common.deptName', 'common.position',
  'common.year', 'common.all', 'common.keyword', 'common.reset', 'common.exportExcel',
  'common.noData', 'common.loadFail',
  'vpi.field.trainPlace', 'vpi.field.trainCourse', 'vpi.field.trainForm',
  'vpi.field.beginDate', 'vpi.field.finishDate', 'vpi.field.result',
];

/** Đơn vị thời lượng (EDU_*.CLASS_UNIT) - giống CLASS_UNITS của edu-plan-manager. */
const UNIT_LABELS: Record<string, { key: string; fallback: string }> = {
  '2': { key: 'ess.empEdu.unit.hour', fallback: 'Tiếng' },
  '1': { key: 'ess.empEdu.unit.day', fallback: 'Ngày' },
  '0': { key: 'ess.empEdu.unit.month', fallback: 'Tháng' },
};

/** Bỏ dấu tiếng Việt + chữ hoa để tìm kiếm không phân biệt dấu. */
function normalize(value: string | null | undefined): string {
  return (value ?? '')
    .normalize('NFD')
    .replace(/[̀-ͯ]/g, '')
    .replace(/đ/g, 'd')
    .replace(/Đ/g, 'D')
    .toUpperCase()
    .trim();
}

/**
 * Thông tin đào tạo cá nhân (ESS) - menu /ess/empinfo/essViewEmpEdu.
 * Nhân viên đăng nhập xem các khóa đào tạo mình đã tham gia (BE lọc theo PERSON_ID trong session).
 * Dữ liệu ít nên lọc theo năm / từ khóa ngay ở client.
 */
@Component({
  selector: 'app-ess-view-emp-edu',
  standalone: true,
  imports: [TableQuickFilterDirective, CommonModule, FormsModule, NzButtonModule, NzInputModule, NzSelectModule, NzTableModule, TranslatePipe],
  templateUrl: './ess-view-emp-edu.component.html',
  styleUrl: './ess-view-emp-edu.component.css',
})
export class EssViewEmpEduComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;

  readonly employee = signal<EssEmpEduEmployee | null>(null);
  readonly trainings = signal<EssEmpEduTraining[]>([]);
  readonly loading = signal(false);

  readonly year = signal<string | null>(null);
  readonly keyword = signal('');

  pageIndex = 1;
  pageSize = PAGE_SIZE_OPTIONS[0];

  /** Các năm có dữ liệu (theo ngày bắt đầu), mới nhất trước. */
  readonly years = computed(() => {
    const set = new Set<string>();
    this.trainings().forEach((t) => {
      const y = this.yearOf(t);
      if (y) set.add(y);
    });
    return [...set].sort((a, b) => b.localeCompare(a));
  });

  readonly filtered = computed(() => {
    const y = this.year();
    const kw = normalize(this.keyword());
    return this.trainings().filter((t) => {
      if (y && this.yearOf(t) !== y) return false;
      if (kw && !normalize(`${t.courseNumber ?? ''} ${t.courseName ?? ''}`).includes(kw)) return false;
      return true;
    });
  });

  constructor(
    private readonly api: EssViewEmpEduService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
    this.load();
  }

  load(): void {
    this.loading.set(true);
    this.api.getList().subscribe({
      next: (res) => {
        this.employee.set(res?.employee ?? null);
        this.trainings.set(res?.data ?? []);
        this.loading.set(false);
      },
      error: () => {
        this.trainings.set([]);
        this.loading.set(false);
        this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }

  onYearChange(value: string | null): void {
    this.year.set(value);
    this.pageIndex = 1;
  }

  onKeywordChange(value: string): void {
    this.keyword.set(value ?? '');
    this.pageIndex = 1;
  }

  reset(): void {
    this.year.set(null);
    this.keyword.set('');
    this.pageIndex = 1;
  }

  /** "1 Ngày", "8 Tiếng"... */
  duration(t: EssEmpEduTraining): string {
    if (!t.impleClassHour) return '';
    const unit = t.impleClassUnit != null ? UNIT_LABELS[t.impleClassUnit] : undefined;
    return unit ? `${t.impleClassHour} ${this.i18n.t(unit.key, unit.fallback)}` : t.impleClassHour;
  }

  rowNo(index: number): number {
    return (this.pageIndex - 1) * this.pageSize + index + 1;
  }

  exportExcel(): void {
    const rows = this.filtered();
    if (rows.length === 0) {
      this.message.warning(this.i18n.t('common.noData', 'Không có dữ liệu'));
      return;
    }
    const headers = [
      this.i18n.t('common.stt', 'STT'),
      this.i18n.t('ess.empEdu.courseNumber', 'Mã khóa học'),
      this.i18n.t('ess.empEdu.courseName', 'Tên khóa học'),
      this.i18n.t('vpi.field.trainCourse', 'Chương trình đào tạo'),
      this.i18n.t('ess.empEdu.trainType', 'Loại hình đào tạo'),
      this.i18n.t('vpi.field.trainForm', 'Hình thức đào tạo'),
      this.i18n.t('ess.empEdu.period', 'Kỳ'),
      this.i18n.t('vpi.field.beginDate', 'Ngày bắt đầu'),
      this.i18n.t('vpi.field.finishDate', 'Ngày kết thúc'),
      this.i18n.t('ess.empEdu.duration', 'Thời lượng'),
      this.i18n.t('vpi.field.trainPlace', 'Địa điểm đào tạo'),
      this.i18n.t('vpi.field.result', 'Kết quả'),
    ];
    const dataRows = rows.map((t, i) => [
      i + 1, t.courseNumber ?? '', t.courseName ?? '', t.trainDiffName ?? '', t.trainTypeName ?? '',
      t.trainFormName ?? '', t.periodTime ?? '', t.impleStartDate ?? '', t.impleEndDate ?? '',
      this.duration(t), t.trainAddress ?? '', t.evaResult ?? '',
    ]);
    const worksheet = XLSX.utils.aoa_to_sheet([headers, ...dataRows]);
    worksheet['!cols'] = [6, 18, 36, 22, 22, 18, 6, 14, 14, 12, 24, 14].map((wch) => ({ wch }));
    const workbook = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(workbook, worksheet, 'DaoTao');
    const empId = this.employee()?.empId ?? '';
    XLSX.writeFile(workbook, `thong_tin_dao_tao${empId ? '_' + empId : ''}.xlsx`);
  }

  private yearOf(t: EssEmpEduTraining): string | null {
    const m = t.impleStartDate?.match(/(\d{4})$/);
    return m ? m[1] : null;
  }
}
