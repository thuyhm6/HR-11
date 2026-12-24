import { CommonModule, formatDate } from '@angular/common';
import { Component, ElementRef, OnInit, ViewChild, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { forkJoin } from 'rxjs';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzModalModule, NzModalService } from 'ng-zorro-antd/modal';
import { NzSpinModule } from 'ng-zorro-antd/spin';
import { NzMessageService } from 'ng-zorro-antd/message';
import * as XLSX from 'xlsx';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { CodeItem } from '../hrm-info-search/hrm-info-search.model';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import {
  CPNY_HAE, CPNY_HTSV, REC_CODE_PARENTS, REC_COMMON_I18N_KEYS, RecCodeKey,
} from '../shared/recruit/recruit-common.model';
import { RecruitCommonService } from '../shared/recruit/recruit-common.service';
import {
  RPH_IMPORT_COLUMNS_HAE, RPH_IMPORT_COLUMNS_HTSV, RPH_LEGACY_HTSV_COLUMN_INDEX, RecEmployee, RecSearchCriteria, RphImportColumn,
} from './rec-page-hub.model';

/** File mẫu gốc HTSV (templates/HTSV/AddBatch_RecPage.xlsx) - xem LegacyExcelTemplateServiceImpl. */
const LEGACY_TEMPLATE_URL = '/sy/excel/api/legacyTemplate?file=AddBatch_RecPage';
import { RecPageHubService } from './rec-page-hub.service';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
const I18N_KEYS = [
  ...REC_COMMON_I18N_KEYS,
  ...RPH_IMPORT_COLUMNS_HTSV.map((c) => c.labelKey),
  ...RPH_IMPORT_COLUMNS_HAE.map((c) => c.labelKey),
  'hrm.recruit.recPageHub.addTitle', 'hrm.recruit.recPageHub.editTitle', 'hrm.recruit.downloadCv',
  'hrm.recruit.msg.cvNotFound', 'hrm.recruit.msg.importSuccess', 'hrm.recruit.msg.importEmpty',
  'hrm.recruit.msg.importRowError', 'hrm.recruit.msg.cvBatchResult', 'hrm.recruit.msg.cvBatchUnmatched',
  'hrm.recruit.msg.cvBatchHint', 'hrm.recruit.codeSheet',
  'button.add', 'button.delete', 'common.downloadTemplate', 'common.importExcel', 'common.code', 'common.name',
  'common.addSuccess', 'common.updateSuccess', 'common.deleteSuccess', 'common.confirmDelete',
  'alert.message.delete_fail', 'sys.basic.title.createDate', 'hrm.addRecPage.interviewPeriod.k',
  'hr.viewWorkInfo.title.CPNY_NAME', 'hrm.empinfo.uploadCV', 'hrm.empinfo.haveNotCV',
  'hrm.recruitManage.ATTACHED_FILE', 'pa.ins.alert.message.exportdata.fileAdd', 'hrm.empinfo.UPDATED_BY',
  'hrm.empinfo.UPDATE_DATE',
];

/** Form nhập hồ sơ - ngày dùng Date cho nz-date-picker, chuyển dd/MM/yyyy khi gửi backend. */
interface RphForm extends RecEmployee {
  birthdayDate: Date | null;
  gradDate: Date | null;
  idcardDate: Date | null;
  periodDate: Date | null;
}

function emptyForm(): RphForm {
  return {
    recEmployeeNo: null, empName: '', birthdayDate: null, gradDate: null, idcardDate: null, periodDate: null,
    filePath: null, fileName: null,
  };
}

/**
 * Bản Angular của /hrm/recruit/addRecPageHub (addRecPageHub.jsp + addSingleRecPageHub.jsp, Hanwha_HTSV) -
 * Nhập hồ sơ ứng viên: danh sách bên trái, form chi tiết bên phải (thêm / sửa / xóa / lưu), đính kèm CV,
 * tải file mẫu + import Excel (đọc bằng SheetJS ở client), upload CV hàng loạt (tên file = số giấy tờ).
 * Mẫu nhập và cột hiển thị khác nhau theo công ty đăng nhập (HTSV / HAE) như JSP gốc.
 * Tiền tố id/class: "rph".
 */
@Component({
  selector: 'app-rec-page-hub',
  standalone: true,
  imports: [TableQuickFilterDirective, 
    CommonModule, FormsModule, NzTableModule, NzCardModule, NzInputModule, NzSelectModule, NzButtonModule,
    NzDatePickerModule, NzModalModule, NzSpinModule, TranslatePipe,
  ],
  templateUrl: './rec-page-hub.component.html',
  styleUrl: './rec-page-hub.component.css',
})
export class RecPageHubComponent implements OnInit {
  @ViewChild('rphCvInput') cvInput?: ElementRef<HTMLInputElement>;
  @ViewChild('rphImportInput') importInput?: ElementRef<HTMLInputElement>;
  @ViewChild('rphCvBatchInput') cvBatchInput?: ElementRef<HTMLInputElement>;

  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;
  readonly cpnyId = signal('');

  // ── Tìm kiếm ──
  searchKeyword = '';
  searchPostType: string | null = null;
  searchFinalEdu: string | null = null;
  searchLanguage: string | null = null;

  readonly rows = signal<RecEmployee[]>([]);
  readonly loading = signal(false);
  readonly selectedNo = signal<string | null>(null);
  pageIndex = 1;
  pageSize = 50;

  readonly codes = signal<Record<RecCodeKey, CodeItem[]>>(
    Object.fromEntries(Object.keys(REC_CODE_PARENTS).map((k) => [k, []])) as unknown as Record<RecCodeKey, CodeItem[]>,
  );

  // ── Form ──
  form: RphForm = emptyForm();
  readonly saving = signal(false);
  readonly uploading = signal(false);
  readonly importing = signal(false);

  constructor(
    private readonly api: RecPageHubService,
    private readonly common: RecruitCommonService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
    private readonly modal: NzModalService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
    this.common.getCpnyId().subscribe((c) => this.cpnyId.set(c));
    const keys = Object.keys(REC_CODE_PARENTS) as RecCodeKey[];
    forkJoin(keys.map((k) => this.common.getCodes(k))).subscribe((lists) => {
      const map = {} as Record<RecCodeKey, CodeItem[]>;
      keys.forEach((k, i) => (map[k] = lists[i]));
      this.codes.set(map);
    });
  }

  /** Mẫu HAE chỉ dùng cho công ty HAE; các công ty khác dùng mẫu HTSV (khớp HrRecPageServiceImpl.saveRecPage). */
  get isHtsv(): boolean {
    return this.cpnyId() === CPNY_HTSV;
  }

  get isHae(): boolean {
    return this.cpnyId() === CPNY_HAE;
  }

  private t(key: string, fallback: string): string {
    return this.i18n.t(key, fallback);
  }

  // ==================== Danh sách ====================

  search(): void {
    const criteria: RecSearchCriteria = {
      keyword: this.searchKeyword.trim(),
      postTypeCode: this.isHae ? null : this.searchPostType,
      finalEduCode: this.searchFinalEdu,
      languageAbility: this.isHae ? this.searchLanguage : null,
    };
    this.loading.set(true);
    this.api.getList(criteria).subscribe({
      next: (res) => {
        this.loading.set(false);
        if (!res.success) {
          this.message.error(this.t('common.loadFail', 'Tải dữ liệu thất bại!'));
          return;
        }
        const list = res.data ?? [];
        this.rows.set(list);
        this.pageIndex = 1;
        // Giữ dòng đang chọn; nếu không còn thì mở dòng đầu tiên (giống JSP gốc mở hồ sơ đầu tiên)
        const keep = list.find((r) => r.recEmployeeNo === this.selectedNo());
        if (keep) {
          this.select(keep);
        } else if (list.length && !this.isNewForm()) {
          this.select(list[0]);
        } else if (!list.length && !this.isNewForm()) {
          this.openAdd();
        }
      },
      error: () => {
        this.loading.set(false);
        this.message.error(this.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }

  select(row: RecEmployee): void {
    this.selectedNo.set(row.recEmployeeNo ?? null);
    this.form = {
      ...row,
      birthdayDate: this.parseDate(row.empBirthday),
      gradDate: this.parseDate(row.finalGradDate),
      idcardDate: this.parseDate(row.idcardStartDate),
      periodDate: this.parseDate(row.interviewPeriod),
    };
  }

  isNewForm(): boolean {
    return !this.form.recEmployeeNo && !!this.form.empName;
  }

  openAdd(): void {
    this.selectedNo.set(null);
    this.form = emptyForm();
  }

  /** Người/ngày thay đổi: chưa sửa lần nào thì hiện người/ngày tạo (giống JSP gốc). */
  get changer(): string {
    const f = this.form;
    if (!f.recEmployeeNo) return '';
    return f.updatedBy ? `${f.updatedName ?? ''} (${f.updatedBy})` : f.createdBy ? `${f.createdName ?? ''} (${f.createdBy})` : '';
  }

  get changeDate(): string {
    return (this.form.updatedBy ? this.form.updateDate : this.form.createDate) ?? '';
  }

  // ==================== Lưu / Xóa ====================

  save(): void {
    if (!this.form.empName?.trim()) {
      this.message.warning(this.t('hrm.recruit.msg.nameRequired', 'Vui lòng nhập họ tên!'));
      return;
    }
    if (this.isHtsv && !this.form.filePath) {
      this.message.warning(this.t('hr.viewCondSql.title.UploadCV', 'Phải có tệp đính kèm (CV)'));
      return;
    }
    this.modal.confirm({
      nzTitle: this.t('common.confirm', 'Xác nhận'),
      nzContent: this.t('zxc.hr.viewEvaluate.title.SAVE_CONFIRM', 'Đồng ý lưu không?'),
      nzOkText: this.t('common.confirm', 'Xác nhận'),
      nzCancelText: this.t('common.cancel', 'Hủy'),
      nzOnOk: () => this.doSave(),
    });
  }

  private doSave(): void {
    const f = this.form;
    const isNew = !f.recEmployeeNo;
    const dto: RecEmployee = {
      recEmployeeNo: f.recEmployeeNo,
      empName: f.empName?.trim(),
      deptName: f.deptName,
      certTypeCode: f.certTypeCode,
      certNumber: f.certNumber?.trim(),
      empTelphone: f.empTelphone,
      empAddress: f.empAddress,
      sexCode: f.sexCode,
      nationalityCode: f.nationalityCode,
      maritalStatusCode: f.maritalStatusCode,
      empBirthday: this.fmt(f.birthdayDate),
      finalSchool: f.finalSchool,
      finalEduCode: f.finalEduCode,
      subject: f.subject,
      finalGradDate: this.fmt(f.gradDate),
      empEmail: f.empEmail,
      postTypeCode: f.postTypeCode,
      workExperience: f.workExperience?.toString().trim(),
      oldCompany: f.oldCompany,
      interviewPeriod: this.fmt(f.periodDate),
      idcardStartDate: this.fmt(f.idcardDate),
      idcardAddress: f.idcardAddress,
      graduationAchievement: f.graduationAchievement,
      averageScore: f.averageScore?.toString().trim(),
      languageAbility: f.languageAbility,
      filePath: f.filePath,
      fileName: f.fileName,
    };
    this.saving.set(true);
    this.api.save(dto).subscribe({
      next: (res) => {
        this.saving.set(false);
        if (!res.success) {
          this.message.error(this.common.errorText(res));
          return;
        }
        this.message.success(isNew
          ? this.t('common.addSuccess', 'Thêm mới thành công!')
          : this.t('common.updateSuccess', 'Cập nhật thành công!'));
        this.selectedNo.set(res.data ?? null);
        this.form = emptyForm();
        this.search();
      },
      error: () => {
        this.saving.set(false);
        this.message.error(this.t('alert.message.add_fail', 'Lưu thất bại!'));
      },
    });
  }

  confirmDelete(): void {
    const no = this.form.recEmployeeNo;
    if (!no) {
      this.message.warning(this.t('hrm.recruit.msg.selectCandidate', 'Vui lòng chọn ứng viên!'));
      return;
    }
    this.modal.confirm({
      nzTitle: this.t('common.confirm', 'Xác nhận'),
      nzContent: this.t('common.confirmDelete', 'Bạn có chắc muốn xóa không?'),
      nzOkText: this.t('button.delete', 'Xóa'),
      nzOkDanger: true,
      nzCancelText: this.t('common.cancel', 'Hủy'),
      nzOnOk: () => this.doDelete(no),
    });
  }

  private doDelete(no: string): void {
    this.api.delete(no).subscribe({
      next: (res) => {
        if (!res.success) {
          this.message.error(this.common.errorText(res, 'alert.message.delete_fail', 'Xóa thất bại!'));
          return;
        }
        this.message.success(this.t('common.deleteSuccess', 'Xóa thành công!'));
        this.selectedNo.set(null);
        this.form = emptyForm();
        this.search();
      },
      error: () => this.message.error(this.t('alert.message.delete_fail', 'Xóa thất bại!')),
    });
  }

  // ==================== File CV đính kèm ====================

  pickCv(): void {
    this.cvInput?.nativeElement.click();
  }

  onCvSelected(event: Event): void {
    const input = event.target as HTMLInputElement;
    const file = input.files?.[0];
    input.value = '';
    if (!file) return;
    this.uploading.set(true);
    this.api.uploadCv(file).subscribe({
      next: (res) => {
        this.uploading.set(false);
        if (!res.success || !res.data) {
          this.message.error(this.common.errorText(res));
          return;
        }
        this.form.filePath = res.data.filePath;
        this.form.fileName = res.data.fileName;
      },
      error: () => {
        this.uploading.set(false);
        this.message.error(this.t('alert.message.add_fail', 'Lưu thất bại!'));
      },
    });
  }

  removeCv(): void {
    this.form.filePath = null;
    this.form.fileName = null;
  }

  /** File mới chọn nhưng chưa lưu hồ sơ thì chưa tải được từ server. */
  canDownloadCv(): boolean {
    const saved = this.rows().find((r) => r.recEmployeeNo === this.form.recEmployeeNo);
    return !!saved?.filePath && saved.filePath === this.form.filePath;
  }

  downloadCv(): void {
    const no = this.form.recEmployeeNo;
    if (!no || !this.canDownloadCv()) return;
    this.common.downloadCv(no, this.form.fileName).subscribe((ok) => {
      if (!ok) this.message.warning(this.t('hrm.recruit.msg.cvNotFound', 'Không tìm thấy file CV!'));
    });
  }

  // ==================== Upload CV hàng loạt (uploadWindowPhoto upload_CV bản gốc) ====================

  pickCvBatch(): void {
    this.message.info(this.t('hrm.recruit.msg.cvBatchHint', 'Tên file CV phải là số giấy tờ của ứng viên (VD: 012345678.pdf)'));
    this.cvBatchInput?.nativeElement.click();
  }

  onCvBatchSelected(event: Event): void {
    const input = event.target as HTMLInputElement;
    const files = Array.from(input.files ?? []);
    input.value = '';
    if (!files.length) return;
    this.uploading.set(true);
    this.api.uploadCvBatch(files).subscribe({
      next: (res) => {
        this.uploading.set(false);
        if (!res.success || !res.data) {
          this.message.error(this.common.errorText(res));
          return;
        }
        const r = res.data;
        let content = this.t('hrm.recruit.msg.cvBatchResult', 'Đã gắn CV cho {0} hồ sơ.').replace('{0}', String(r.matched));
        if (r.unmatched?.length) {
          content += `<br>${this.t('hrm.recruit.msg.cvBatchUnmatched', 'File không khớp số giấy tờ:')} ${this.escape(r.unmatched.join(', '))}`;
        }
        this.searchAfterCvUpload(content);
      },
      error: () => {
        this.uploading.set(false);
        this.message.error(this.t('alert.message.add_fail', 'Lưu thất bại!'));
      },
    });
  }

  /** Sau khi upload CV: tải lại danh sách và liệt kê ứng viên chưa có CV (UPLOAD_STATUS=1 bản gốc). */
  private searchAfterCvUpload(content: string): void {
    this.search();
    this.api.getList({}).subscribe((res) => {
      const noCv = (res.data ?? []).filter((r) => !r.fileName).map((r) => r.empName ?? '');
      let html = content;
      if (noCv.length) {
        html += `<br><br>${this.escape(noCv.join(', '))}: ${this.t('hrm.empinfo.haveNotCV', 'Have not CV, check again please!')}`;
      }
      this.modal.info({ nzTitle: this.t('hrm.empinfo.uploadCV', 'Upload CV'), nzContent: html });
    });
  }

  // ==================== File mẫu + Import Excel ====================

  private get importColumns(): RphImportColumn[] {
    return this.isHae ? RPH_IMPORT_COLUMNS_HAE : RPH_IMPORT_COLUMNS_HTSV;
  }

  /**
   * HTSV: tải file mẫu gốc AddBatch_RecPage (downloadExcelAddRecTemplate bản gốc - có sheet TemplateCode + dropdown).
   * HAE: tạo file mẫu .xlsx ở client: sheet nhập liệu + sheet danh mục mã (nhập mã hoặc tên đều được).
   */
  downloadTemplate(): void {
    if (!this.isHae) {
      window.location.href = LEGACY_TEMPLATE_URL;
      return;
    }
    const cols = this.importColumns;
    const header = cols.map((c) => {
      const label = this.t(c.labelKey, c.fallback);
      return c.type === 'date' ? `${label} (DD/MM/YYYY)` : label;
    });
    const sheet = XLSX.utils.aoa_to_sheet([header]);
    sheet['!cols'] = cols.map((c) => ({ wch: c.width ?? 16 }));

    const codeRows: (string | null)[][] = [];
    const codeCols = cols.filter((c) => c.type === 'code' && c.codeKey);
    const maxLen = Math.max(0, ...codeCols.map((c) => this.codes()[c.codeKey!].length));
    codeRows.push(codeCols.flatMap((c) => [this.t(c.labelKey, c.fallback), '']));
    codeRows.push(codeCols.flatMap(() => [this.t('common.code', 'Mã'), this.t('common.name', 'Tên')]));
    for (let i = 0; i < maxLen; i++) {
      codeRows.push(codeCols.flatMap((c) => {
        const item = this.codes()[c.codeKey!][i];
        return item ? [item.codeNo, item.codeName] : [null, null];
      }));
    }
    const codeSheet = XLSX.utils.aoa_to_sheet(codeRows);
    codeSheet['!cols'] = codeCols.flatMap(() => [{ wch: 12 }, { wch: 24 }]);

    const book = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(book, sheet, 'RecPage');
    XLSX.utils.book_append_sheet(book, codeSheet, this.t('hrm.recruit.codeSheet', 'Danh mục mã').slice(0, 31));
    XLSX.writeFile(book, `AddBatch_RecPage_${this.cpnyId() || 'HR'}.xlsx`);
  }

  pickImport(): void {
    this.importInput?.nativeElement.click();
  }

  onImportSelected(event: Event): void {
    const input = event.target as HTMLInputElement;
    const file = input.files?.[0];
    input.value = '';
    if (!file) return;
    const reader = new FileReader();
    reader.onload = () => {
      try {
        const book = XLSX.read(reader.result as ArrayBuffer, { type: 'array', cellDates: true });
        const sheet = book.Sheets[book.SheetNames[0]];
        const matrix = XLSX.utils.sheet_to_json<unknown[]>(sheet, { header: 1, raw: true, defval: null });
        const legacyHeader = this.isHae ? -1 : this.findLegacyHeader(matrix);
        if (legacyHeader >= 0) {
          this.importMatrix(matrix.slice(legacyHeader + 1), RPH_LEGACY_HTSV_COLUMN_INDEX, legacyHeader + 2);
        } else {
          this.importMatrix(matrix.slice(1));
        }
      } catch {
        this.message.error(this.t('hrm.recruit.msg.importEmpty', 'File không có dữ liệu hợp lệ!'));
      }
    };
    reader.readAsArrayBuffer(file);
  }

  /**
   * Dòng tiêu đề của mẫu gốc AddBatch_RecPage (dòng 5, sau 4 dòng hướng dẫn - người dùng có thể đã xóa các dòng
   * hướng dẫn như bản gốc yêu cầu); -1 nếu file theo mẫu tạo ở client.
   */
  private findLegacyHeader(matrix: unknown[][]): number {
    const norm = (v: unknown) => String(v ?? '').replace(/\s+/g, ' ').trim().toLowerCase();
    for (let r = 0; r < Math.min(matrix.length, 20); r++) {
      const line = matrix[r] ?? [];
      if (norm(line[0]) === 'name' && norm(line[1]).startsWith('type of certificate')) return r;
    }
    return -1;
  }

  /**
   * @param colIndex cột Excel của từng cột import (mặc định cột thứ i)
   * @param firstRowNo số dòng Excel của matrix[0] (để báo lỗi đúng dòng)
   */
  private importMatrix(matrix: unknown[][], colIndex?: number[], firstRowNo = 2): void {
    const cols = this.importColumns;
    const rows: RecEmployee[] = [];
    for (let r = 0; r < matrix.length; r++) {
      const line = matrix[r] ?? [];
      if (!line.some((v) => v !== null && String(v).trim() !== '')) continue;
      // Không có họ tên (cột đầu) -> bỏ qua dòng (vd dòng dữ liệu mẫu của file mẫu gốc) trước khi kiểm tra từng ô
      const nameCell = line[colIndex ? colIndex[0] : 0];
      if (nameCell === null || nameCell === undefined || String(nameCell).trim() === '') continue;
      const dto: Record<string, string | null> = {};
      for (let c = 0; c < cols.length; c++) {
        const col = cols[c];
        const value = this.cellValue(line[colIndex ? colIndex[c] : c], col);
        if (value === undefined) {
          this.message.error(`${this.t('hrm.recruit.msg.importRowError', 'Lỗi dữ liệu tại dòng')} ${r + firstRowNo}: ${this.t(col.labelKey, col.fallback)}`);
          return;
        }
        dto[col.field] = value;
      }
      if (!dto['empName']) continue;
      rows.push(dto as RecEmployee);
    }
    if (!rows.length) {
      this.message.warning(this.t('hrm.recruit.msg.importEmpty', 'File không có dữ liệu hợp lệ!'));
      return;
    }
    this.importing.set(true);
    this.api.importRows(rows).subscribe({
      next: (res) => {
        this.importing.set(false);
        if (!res.success) {
          const row = res.errorMessage && /^\d+$/.test(res.errorMessage) ? ` (${this.t('hrm.recruit.msg.importRowError', 'Lỗi dữ liệu tại dòng')} ${+res.errorMessage + 1})` : '';
          this.message.error(this.common.errorText(res) + row);
          return;
        }
        this.message.success(this.t('hrm.recruit.msg.importSuccess', 'Import thành công {0} hồ sơ!').replace('{0}', String(res.data ?? 0)));
        this.search();
      },
      error: () => {
        this.importing.set(false);
        this.message.error(this.t('alert.message.add_fail', 'Lưu thất bại!'));
      },
    });
  }

  /** Chuẩn hóa giá trị ô Excel theo kiểu cột - trả về undefined nếu dữ liệu sai (ngày / số / mã không tồn tại). */
  private cellValue(raw: unknown, col: RphImportColumn): string | null | undefined {
    if (raw === null || raw === undefined || String(raw).trim() === '') return null;
    if (col.type === 'date') {
      if (raw instanceof Date) return formatDate(raw, 'dd/MM/yyyy', 'en-US');
      const d = this.parseDate(String(raw).trim()) ?? this.parseYmd(String(raw).trim());
      return d ? formatDate(d, 'dd/MM/yyyy', 'en-US') : undefined;
    }
    const text = String(raw).trim();
    if (col.type === 'number') {
      return /^\d+(\.\d+)?$/.test(text) ? text : undefined;
    }
    if (col.type === 'code' && col.codeKey) {
      const list = this.codes()[col.codeKey];
      const upper = text.toUpperCase();
      const hit = list.find((c) => c.codeNo === text || (c.codeName ?? '').trim().toUpperCase() === upper);
      return hit ? hit.codeNo : undefined;
    }
    return text;
  }

  // ==================== Helpers ====================

  codeName(key: RecCodeKey, codeNo: string | null | undefined): string {
    return this.codes()[key].find((c) => c.codeNo === codeNo)?.codeName ?? '';
  }

  private fmt(d: Date | null): string {
    return d ? formatDate(d, 'dd/MM/yyyy', 'en-US') : '';
  }

  /** dd/MM/yyyy → Date. */
  private parseDate(s: string | null | undefined): Date | null {
    const m = /^(\d{1,2})[/.\-](\d{1,2})[/.\-](\d{4})$/.exec((s ?? '').trim());
    if (!m) return null;
    const d = new Date(+m[3], +m[2] - 1, +m[1]);
    return isNaN(d.getTime()) || d.getDate() !== +m[1] ? null : d;
  }

  /** yyyy/MM/dd (định dạng lưu cũ trong file import) → Date. */
  private parseYmd(s: string): Date | null {
    const m = /^(\d{4})[/.\-](\d{1,2})[/.\-](\d{1,2})$/.exec(s);
    if (!m) return null;
    const d = new Date(+m[1], +m[2] - 1, +m[3]);
    return isNaN(d.getTime()) || d.getDate() !== +m[3] ? null : d;
  }

  private escape(s: string): string {
    return s.replace(/[&<>"']/g, (ch) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[ch]!));
  }
}
