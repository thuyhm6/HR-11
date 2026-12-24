import { CommonModule } from '@angular/common';
import { Component, EventEmitter, Input, OnInit, Output, ViewChild, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzCheckboxModule } from 'ng-zorro-antd/checkbox';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzModalModule, NzModalService } from 'ng-zorro-antd/modal';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzTableModule } from 'ng-zorro-antd/table';
import * as XLSX from 'xlsx';
import { EduFile } from '../edu-common/edu-common.model';
import { EduFileAttachComponent, FileAttachApi } from '../edu-common/edu-file-attach.component';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { empIdCell } from '../shared/excel-export.util';
import { fromIsoDate, isoToDisplay, toIsoDate } from '../shared/iso-date.util';
import { VpiInfo } from './view-personal-info.model';
import { ViewPersonalInfoService } from './view-personal-info.service';
import { VPI_CODE, VpiCode, VpiRecordType } from './vpi-edit.model';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
/** Một bản ghi / form ở dạng chung key -> giá trị; kiểu thật theo type: VpiLanguageEdit | VpiSpecialEdit | VpiDocumentEdit. */
type RecordRow = Record<string, string | null | undefined>;

interface RecordField {
  key: string;
  kind: 'text' | 'code' | 'date' | 'yn' | 'area';
  i18n: string;
  fb: string;
  max?: number;
  parentCode?: string;
  required?: boolean;
  /** Field chứa tên hiển thị của code trên danh sách. */
  nameKey?: string;
}

interface RecordConfig {
  noKey: 'languageNo' | 'specialNo' | 'passperNo';
  titleKey: string;
  titleFb: string;
  excelName: string;
  fields: RecordField[];
  changedByKey: string;
  changedDateKey: string;
}

const REMARK: RecordField = { key: 'remark', kind: 'area', i18n: 'common.remark', fb: 'Ghi chú', max: 1000 };

/** Cấu hình 3 loại bản ghi: danh sách cột + form lấy từ cùng 1 khai báo. max = độ dài cột DB. */
const CONFIGS: Record<VpiRecordType, RecordConfig> = {
  // viewForeignLanguage
  language: {
    noKey: 'languageNo', titleKey: 'vpi.section.language', titleFb: 'Trình độ ngoại ngữ', excelName: 'ForeignLanguage',
    changedByKey: 'changedBy', changedDateKey: 'changedDate',
    fields: [
      { key: 'languageType', kind: 'text', i18n: 'vpi.field.language', fb: 'Ngôn ngữ', max: 30, required: true },
      { key: 'basicLanguage', kind: 'yn', i18n: 'hrm.empinfo.Whether_basic_language', fb: 'Ngôn ngữ chính' },
      { key: 'combined', kind: 'code', i18n: 'vpi.field.general', fb: 'Tổng hợp', parentCode: VPI_CODE.languageLevel, nameKey: 'combinedName' },
      { key: 'say', kind: 'code', i18n: 'vpi.field.speaking', fb: 'Nói', parentCode: VPI_CODE.languageLevel, nameKey: 'sayName' },
      { key: 'read', kind: 'code', i18n: 'vpi.field.reading', fb: 'Đọc', parentCode: VPI_CODE.languageLevel, nameKey: 'readName' },
      { key: 'write', kind: 'code', i18n: 'vpi.field.writing', fb: 'Viết', parentCode: VPI_CODE.languageLevel, nameKey: 'writeName' },
      REMARK,
    ],
  },
  // viewSpecialMatter
  special: {
    noKey: 'specialNo', titleKey: 'vpi.tab.special', titleFb: 'Hạng mục đặc biệt', excelName: 'SpecialMatter',
    changedByKey: 'updatedByName', changedDateKey: 'updateDate',
    fields: [
      { key: 'inforDisCode', kind: 'code', i18n: 'vpi.field.infoCode', fb: 'Mã thông tin', parentCode: VPI_CODE.inforDis, nameKey: 'inforDisName' },
      { key: 'startDate', kind: 'date', i18n: 'ess.empInfo.start_date', fb: 'Ngày bắt đầu' },
      { key: 'endDate', kind: 'date', i18n: 'ess.empInfo.end_date', fb: 'Ngày kết thúc' },
      { key: 'specialContent', kind: 'area', i18n: 'hrm.contract.content', fb: 'Nội dung', max: 1000 },
    ],
  },
  // viewPassportPerson
  document: {
    noKey: 'passperNo', titleKey: 'vpi.tab.document', titleFb: 'Thông tin bằng cấp', excelName: 'PassportPerson',
    changedByKey: 'changedBy', changedDateKey: 'changedDate',
    fields: [
      { key: 'relationName', kind: 'text', i18n: 'epi.field.fullName', fb: 'Họ tên', max: 30 },
      { key: 'relation', kind: 'code', i18n: 'epi.field.relationship', fb: 'Quan hệ', parentCode: VPI_CODE.relation, nameKey: 'relationCodeName' },
      { key: 'certificateTypeCode', kind: 'code', i18n: 'vpi.field.docName', fb: 'Tên bằng cấp', parentCode: VPI_CODE.certificateType, nameKey: 'certificateTypeName' },
      { key: 'certificateNum', kind: 'text', i18n: 'vpi.field.docNo', fb: 'Mã bằng cấp', max: 50 },
      { key: 'certificateDate', kind: 'date', i18n: 'vpi.field.expireDate', fb: 'Ngày hết hạn' },
      { key: 'officeCode', kind: 'code', i18n: 'epi.field.issuingAuthority', fb: 'Nơi cấp', parentCode: VPI_CODE.office, nameKey: 'officeName' },
      REMARK,
    ],
  },
};

/**
 * Popup quản lý Trình độ ngoại ngữ / Hạng mục đặc biệt / Thông tin bằng cấp của 1 nhân viên (Thêm / Sửa / Xóa / Xuất
 * Excel + file đính kèm) - gộp 3 trang gốc viewForeignLanguage / viewSpecialMatter / viewPassportPerson (dự án HTSV)
 * vì cùng bố cục danh sách + form, chỉ khác các trường dữ liệu (xem CONFIGS).
 */
@Component({
  selector: 'app-vpi-record-modal',
  standalone: true,
  imports: [TableQuickFilterDirective, 
    CommonModule, FormsModule, NzButtonModule, NzCheckboxModule, NzDatePickerModule, NzInputModule, NzModalModule,
    NzSelectModule, NzTableModule, TranslatePipe, EduFileAttachComponent,
  ],
  templateUrl: './vpi-record-modal.component.html',
})
export class VpiRecordModalComponent implements OnInit {
  @Input({ required: true }) type!: VpiRecordType;
  @Input({ required: true }) info!: VpiInfo;
  /** Có thêm / sửa / xóa thành công - trang cha tải lại tab. */
  @Output() changed = new EventEmitter<void>();
  @Output() closed = new EventEmitter<void>();

  @ViewChild(EduFileAttachComponent) private attach?: EduFileAttachComponent;

  config!: RecordConfig;
  fileApi!: FileAttachApi;

  readonly visible = signal(true);
  readonly loading = signal(false);
  readonly saving = signal(false);
  readonly rows = signal<RecordRow[]>([]);
  readonly checkedNos = signal<ReadonlySet<string>>(new Set());
  readonly codes = signal<Record<string, VpiCode[]>>({});
  readonly files = signal<EduFile[]>([]);
  /** null = đang thêm mới. */
  readonly editingNo = signal<string | null>(null);

  form: RecordRow = {};
  dates: Record<string, Date | null> = {};

  constructor(
    private readonly api: ViewPersonalInfoService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
    private readonly modal: NzModalService,
  ) {}

  ngOnInit(): void {
    this.config = CONFIGS[this.type];
    this.fileApi = this.api.fileApi(this.type, this.info.personId);
    this.config.fields.filter((f) => f.parentCode).forEach((f) =>
      this.api.getCodes(f.parentCode!).subscribe({
        next: (list) => this.codes.update((m) => ({ ...m, [f.key]: list ?? [] })),
        error: () => this.loadFailed(),
      }),
    );
    this.addNew();
    this.load();
  }

  private load(): void {
    this.loading.set(true);
    this.checkedNos.set(new Set());
    this.api.getRecords(this.type, this.info.personId).subscribe({
      next: (list) => {
        this.loading.set(false);
        this.rows.set((list ?? []) as unknown as RecordRow[]);
      },
      error: () => {
        this.loading.set(false);
        this.loadFailed();
      },
    });
  }

  // ==================== Danh sách ====================

  no(row: RecordRow): string {
    return row[this.config.noKey] ?? '';
  }

  cellText(row: RecordRow, f: RecordField): string {
    switch (f.kind) {
      case 'code': return row[f.nameKey!] ?? '';
      case 'date': return isoToDisplay(row[f.key]);
      case 'yn': return row[f.key] === 'Y' ? this.i18n.t('common.yes', 'Có') : this.i18n.t('common.no', 'Không');
      default: return row[f.key] ?? '';
    }
  }

  changedDate(row: RecordRow): string {
    return isoToDisplay(row[this.config.changedDateKey]);
  }

  get allChecked(): boolean {
    return this.rows().length > 0 && this.checkedNos().size === this.rows().length;
  }

  toggleRow(row: RecordRow, checked: boolean): void {
    const next = new Set(this.checkedNos());
    if (checked) next.add(this.no(row));
    else next.delete(this.no(row));
    this.checkedNos.set(next);
  }

  toggleAll(checked: boolean): void {
    this.checkedNos.set(new Set(checked ? this.rows().map((r) => this.no(r)) : []));
  }

  // ==================== Form ====================

  addNew(): void {
    this.editingNo.set(null);
    this.form = {};
    this.config.fields.forEach((f) => (this.form[f.key] = f.kind === 'yn' ? 'N' : null));
    this.dates = {};
    this.files.set([]);
  }

  edit(row: RecordRow): void {
    const no = this.no(row);
    this.editingNo.set(no);
    this.form = {};
    this.dates = {};
    this.config.fields.forEach((f) => {
      if (f.kind === 'date') this.dates[f.key] = fromIsoDate(row[f.key]);
      else this.form[f.key] = row[f.key] ?? null;
    });
    this.files.set([]);
    this.api.getFiles(this.type, this.info.personId, no).subscribe({
      next: (list) => {
        if (this.editingNo() === no) this.files.set(list ?? []);
      },
      error: () => this.loadFailed(),
    });
  }

  save(): void {
    const missing = this.config.fields.find((f) => f.required && !this.form[f.key]?.trim());
    if (missing) {
      this.message.error(`${this.i18n.t(missing.i18n, missing.fb)}: ${this.i18n.t('common.required', 'Bắt buộc nhập')}`);
      return;
    }
    const record: RecordRow = { personId: this.info.personId, [this.config.noKey]: this.editingNo() };
    this.config.fields.forEach((f) => {
      record[f.key] = f.kind === 'date' ? toIsoDate(this.dates[f.key]) : this.form[f.key]?.trim() || null;
    });
    this.saving.set(true);
    this.api.saveRecord(this.type, record as never).subscribe({
      next: (recordNo) => {
        this.editingNo.set(recordNo); // file lỗi thì bấm Lưu lại là sửa đúng bản ghi này, không thêm trùng
        this.saveFiles(recordNo);
      },
      error: () => {
        this.saving.set(false);
        this.message.error(this.i18n.t('common.saveFail', 'Lưu thất bại!'));
      },
    });
  }

  private saveFiles(recordNo: string): void {
    this.attach!.commit(recordNo).subscribe({
      next: () => {
        this.saving.set(false);
        this.message.success(this.i18n.t('common.saveSuccess', 'Lưu thành công!'));
        this.addNew();
        this.afterChange();
      },
      error: () => {
        this.saving.set(false);
        this.message.error(this.i18n.t('edu.common.msg.uploadFail', 'Tải file lên thất bại!'));
        this.afterChange();
      },
    });
  }

  deleteChecked(): void {
    const nos = [...this.checkedNos()];
    if (nos.length === 0) {
      this.message.warning(
        this.i18n.t('ar.alert.message.viewArAnnualStandard.choosedelete', 'Xin chọn thông tin trước khi xóa!'));
      return;
    }
    this.modal.confirm({
      nzTitle: this.i18n.t('hrm.alert.empinfo.Sure.delete', 'Đồng ý Xóa không?'),
      nzOkText: this.i18n.t('common.delete', 'Xóa'),
      nzOkDanger: true,
      nzCancelText: this.i18n.t('common.cancel', 'Hủy'),
      nzOnOk: () => this.doDelete(nos),
    });
  }

  private doDelete(nos: string[]): void {
    this.loading.set(true);
    this.api.deleteRecords(this.type, this.info.personId, nos).subscribe({
      next: () => {
        this.message.success(this.i18n.t('common.deleteSuccess', 'Xóa thành công!'));
        if (nos.includes(this.editingNo() ?? '')) this.addNew();
        this.afterChange();
      },
      error: () => {
        this.loading.set(false);
        this.message.error(this.i18n.t('common.deleteFail', 'Xóa thất bại!'));
      },
    });
  }

  private afterChange(): void {
    this.changed.emit();
    this.load();
  }

  // ==================== Excel ====================

  exportExcel(): void {
    const headers = [
      this.i18n.t('empSearch.col.no', 'STT'),
      this.i18n.t('common.empId', 'Mã nhân viên'),
      this.i18n.t('common.empName', 'Họ tên'),
      ...this.config.fields.map((f) => this.i18n.t(f.i18n, f.fb)),
      this.i18n.t('vpi.field.changedBy', 'Người thay đổi'),
      this.i18n.t('vpi.field.changedDate', 'Thời gian thay đổi'),
    ];
    const data = this.rows().map((r, i) => [
      i + 1, empIdCell(this.info.empId), this.info.localName,
      ...this.config.fields.map((f) => this.cellText(r, f)),
      r[this.config.changedByKey] ?? '', this.changedDate(r),
    ]);
    const book = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(book, XLSX.utils.aoa_to_sheet([headers, ...data]), 'Sheet1');
    XLSX.writeFile(book, `${this.config.excelName}_${this.info.empId}.xlsx`);
  }

  private loadFailed(): void {
    this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
  }
}
