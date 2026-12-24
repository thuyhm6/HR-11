import { CommonModule } from '@angular/common';
import { Component, computed, inject, output, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzAutocompleteModule } from 'ng-zorro-antd/auto-complete';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { isMonthYear } from '../shared/month-year.util';
import { EmployeeOption, HrWorkExperienceDto, WorkExperienceSavePayload } from './work-experience-info.model';
import { WorkExperienceInfoService } from './work-experience-info.service';

const I18N_KEYS = [
  'common.save', 'common.close', 'common.saveSuccess', 'common.saveFail', 'hrm.empinfo.common.monthFormat',
  'hrm.empinfo.workexp.addTitle', 'hrm.empinfo.workexp.editTitle', 'hrm.empinfo.workexp.employee',
  'hrm.empinfo.workexp.companyName', 'hrm.empinfo.workexp.deptName', 'hrm.empinfo.workexp.position',
  'hrm.empinfo.workexp.startDate', 'hrm.empinfo.workexp.endDate', 'hrm.empinfo.workexp.duty',
  'hrm.empinfo.workexp.payYear', 'hrm.empinfo.workexp.resignReason', 'hrm.empinfo.workexp.remark',
  'hrm.empinfo.workexp.selectEmp', 'hrm.empinfo.workexp.pleaseSelectAndCompany',
];

interface WorkExpForm {
  workExpNo: number | null;
  personId: string;
  empId: string;
  localName: string;
  cpnyName: string;
  deptName: string;
  position: string;
  startDate: string;
  endDate: string;
  duty: string;
  payYear: string;
  resignReason: string;
  remark: string;
}

const EMPTY_FORM: WorkExpForm = {
  workExpNo: null, personId: '', empId: '', localName: '', cpnyName: '', deptName: '',
  position: '', startDate: '', endDate: '', duty: '', payYear: '', resignReason: '', remark: '',
};

/**
 * Modal Thêm mới / Cập nhật kinh nghiệm làm việc (HR_WORK_EXPERIENCE) dùng chung cho /work-experience-info và
 * /experience-search. Chỉ cho đổi nhân viên khi thêm mới vì mapper update() không ghi PERSON_ID.
 */
@Component({
  selector: 'app-work-experience-form-modal',
  standalone: true,
  imports: [CommonModule, FormsModule, NzAutocompleteModule, NzInputModule, NzModalModule, TranslatePipe],
  templateUrl: './work-experience-form-modal.component.html',
})
export class WorkExperienceFormModalComponent {
  private readonly api = inject(WorkExperienceInfoService);
  private readonly i18n = inject(I18nService);
  private readonly message = inject(NzMessageService);

  /** Phát ra sau khi lưu thành công. */
  readonly saved = output<void>();

  readonly modalVisible = signal(false);
  readonly saving = signal(false);
  readonly isNew = signal(true);
  readonly modalTitle = computed(() =>
    this.isNew()
      ? this.i18n.t('hrm.empinfo.workexp.addTitle', 'Thêm mới Kinh nghiệm làm việc')
      : this.i18n.t('hrm.empinfo.workexp.editTitle', 'Cập nhật Kinh nghiệm làm việc'),
  );
  form: WorkExpForm = { ...EMPTY_FORM };
  private editingRow: HrWorkExperienceDto | null = null;

  empKeyword = '';
  readonly empOptions = signal<EmployeeOption[]>([]);
  private empSearchTimer?: ReturnType<typeof setTimeout>;

  constructor() {
    this.i18n.loadKeys(I18N_KEYS);
  }

  openNew(): void {
    this.isNew.set(true);
    this.editingRow = null;
    this.form = { ...EMPTY_FORM };
    this.empKeyword = '';
    this.empOptions.set([]);
    this.modalVisible.set(true);
  }

  openEdit(row: HrWorkExperienceDto): void {
    this.isNew.set(false);
    this.editingRow = row;
    this.form = {
      workExpNo: row.workExpNo,
      personId: row.personId,
      empId: row.empId || '',
      localName: row.localName || '',
      cpnyName: row.cpnyName || '',
      deptName: row.deptName || '',
      position: row.position || '',
      startDate: row.startDate || '',
      endDate: row.endDate || '',
      duty: row.duty || '',
      payYear: row.payYear || '',
      resignReason: row.resignReason || '',
      remark: row.remark || '',
    };
    this.modalVisible.set(true);
  }

  close(): void {
    this.modalVisible.set(false);
  }

  get employeeDisplay(): string {
    return this.form.empId || this.form.localName ? `${this.form.empId} - ${this.form.localName}` : '';
  }

  /** nz-autocomplete trả về chính option khi chọn, trả về chuỗi khi gõ. */
  onEmpKeywordChange(value: string | EmployeeOption): void {
    if (typeof value !== 'string') {
      this.onEmpSelected(value);
      return;
    }
    this.empKeyword = value;
    this.form.personId = '';
    if (this.empSearchTimer) clearTimeout(this.empSearchTimer);
    const keyword = value.trim();
    if (!keyword) {
      this.empOptions.set([]);
      return;
    }
    this.empSearchTimer = setTimeout(() => {
      this.api.searchEmployees(keyword).subscribe({
        next: (list) => this.empOptions.set(list ?? []),
        error: () => this.empOptions.set([]),
      });
    }, 300);
  }

  private onEmpSelected(option: EmployeeOption): void {
    this.form.personId = option.personId;
    this.form.empId = option.empId;
    this.form.localName = option.localName;
    this.empKeyword = `${option.empId} - ${option.localName}`;
    this.empOptions.set([]);
  }

  save(): void {
    if (!this.form.personId || !this.form.cpnyName) {
      this.message.warning(
        this.i18n.t('hrm.empinfo.workexp.pleaseSelectAndCompany', 'Vui lòng chọn Nhân viên và nhập Tên công ty'),
      );
      return;
    }
    if (!isMonthYear(this.form.startDate, this.editingRow?.startDate) || !isMonthYear(this.form.endDate, this.editingRow?.endDate)) {
      this.message.warning(this.i18n.t('hrm.empinfo.common.monthFormat', 'Vui lòng nhập Từ tháng / Đến tháng theo dạng MM/YYYY'));
      return;
    }
    const { empId: _empId, localName: _localName, ...fields } = this.form;
    // Giữ nguyên các cột không có trên form (mapper update() ghi đè toàn bộ cột)
    const payload: WorkExperienceSavePayload = { ...this.editingRow, ...fields };
    this.saving.set(true);
    this.api.save(payload).subscribe({
      next: () => {
        this.saving.set(false);
        this.modalVisible.set(false);
        this.message.success(this.i18n.t('common.saveSuccess', 'Lưu thành công!'));
        this.saved.emit();
      },
      error: (err) => {
        this.saving.set(false);
        this.message.error(err?.error?.error || this.i18n.t('common.saveFail', 'Lưu thất bại!'));
      },
    });
  }
}
