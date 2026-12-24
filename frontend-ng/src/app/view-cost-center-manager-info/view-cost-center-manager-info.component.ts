import { Component, OnInit, computed, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzModalModule, NzModalService } from 'ng-zorro-antd/modal';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzTableModule } from 'ng-zorro-antd/table';
import * as XLSX from 'xlsx';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { fromIsoDate, isoToDisplay, toIsoDate } from '../shared/iso-date.util';
import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { CodeItem, CostCenterDto } from './view-cost-center-manager-info.model';
import { ViewCostCenterManagerInfoService } from './view-cost-center-manager-info.service';

const I18N_KEYS = [
  'org.title.COST_CENTER_MANAGE', 'org.title.COST_CENTER_NO', 'orgCostCenter.searchName', 'org.title.status',
  'org.title.COST_CENTER_CHINESE.Z', 'org.title.COST_CENTER_ENGLISH.Z', 'org.title.COST_CENTER_VIETNAMESE.Z',
  'org.title.COST_CENTER_KOREAN.Z', 'org.title.START_DATE', 'org.title.END_DATE', 'org.title.BUSINESS_SCOPE',
  'org.title.PROFIT_CENTER', 'org.title.UPDATED_IP', 'org.title.UPDATE_DATE', 'org.title.SELECT', 'org.title.INSERT',
  'org.title.DELETE', 'org.title.SAVE', 'org.title.exportLOtImportExcel', 'org.title.SAVE_CONFIRM',
  'org.title.SELECT_DELETEDATA', 'button.delete.sure', 'orgCostCenter.msg.pleaseEnterCodeNo', 'common.selectAll',
  'common.stt', 'common.noData', 'common.totalRows', 'common.loadFail', 'common.saveFail', 'common.deleteFail',
  'common.confirm', 'common.cancel',
];

type NameField = 'codeName' | 'codeEngName' | 'codeVietnameseName' | 'codeKoreanName';
interface NameColumn {
  field: NameField;
  key: string;
  label: string;
}

const ENGLISH_NAME: NameColumn = { field: 'codeEngName', key: 'org.title.COST_CENTER_ENGLISH.Z', label: 'Tiếng Anh' };
/** Chỉ công ty HAE nhập đủ 4 tên; công ty khác dùng tên tiếng Anh cho mọi ngôn ngữ (như bản gốc). */
const HAE_NAMES: NameColumn[] = [
  { field: 'codeName', key: 'org.title.COST_CENTER_CHINESE.Z', label: 'Tiếng Trung' },
  ENGLISH_NAME,
  { field: 'codeVietnameseName', key: 'org.title.COST_CENTER_VIETNAMESE.Z', label: 'Tiếng Việt' },
  { field: 'codeKoreanName', key: 'org.title.COST_CENTER_KOREAN.Z', label: 'Tiếng Hàn' },
];

interface CostCenterForm extends CostCenterDto {
  start: Date | null;
  end: Date | null;
}

/** DB lưu chuỗi DD/MM/YYYY; trang view-org-cost-center từng cho nhập YYYY-MM-DD nên nhận cả hai. */
function parseDate(s: string | null | undefined): Date | null {
  const m = /^(\d{1,2})\/(\d{1,2})\/(\d{4})/.exec(s ?? '');
  return m ? new Date(+m[3], +m[2] - 1, +m[1]) : fromIsoDate(s);
}

/**
 * Quản lý mã chi phí - chuyển từ /org/orgManage/viewCostCenterManagerInfo + viewAddCostCenterInfo (JSP): danh sách bên
 * trái, bấm 1 dòng để sửa ở form bên phải; các nút Thêm/Xóa/Lưu thao tác trên form.
 */
@Component({
  selector: 'app-view-cost-center-manager-info',
  standalone: true,
  imports: [
    FormsModule, NzButtonModule, NzCardModule, NzDatePickerModule, NzInputModule, NzModalModule, NzSelectModule,
    NzTableModule, TableQuickFilterDirective, TranslatePipe,
  ],
  templateUrl: './view-cost-center-manager-info.component.html',
  styleUrl: './view-cost-center-manager-info.component.css',
})
export class ViewCostCenterManagerInfoComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;
  readonly rows = signal<CostCenterDto[]>([]);
  readonly statuses = signal<CodeItem[]>([]);
  readonly cpnyId = signal('');
  readonly nameColumns = computed(() => (this.cpnyId() === 'HAE' ? HAE_NAMES : [ENGLISH_NAME]));
  readonly loading = signal(false);
  readonly saving = signal(false);

  searchCodeNo = '';
  searchCodeName = '';
  searchActivity: string | null = null;
  form: CostCenterForm = this.emptyForm();

  constructor(
    private readonly api: ViewCostCenterManagerInfoService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
    private readonly modal: NzModalService,
  ) {}

  ngOnInit(): void {
    void this.i18n.loadKeys(I18N_KEYS);
    this.api.getStatusCodes().subscribe({
      next: (list) => {
        this.statuses.set(list ?? []);
        if (!this.form.seq && !this.form.activity) this.form.activity = this.defaultActivity();
      },
      error: () => this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!')),
    });
    this.search();
  }

  private defaultActivity(): string | null {
    return this.statuses()[0]?.codeNo ?? null;
  }

  private emptyForm(): CostCenterForm {
    return {
      seq: null, codeNo: '', codeName: '', codeEngName: '', codeKoreanName: '', codeVietnameseName: '',
      startDate: null, endDate: null, activity: this.defaultActivity(), businessScope: '', profitCenter: '',
      start: new Date(), end: new Date(9999, 11, 31),
    };
  }

  /** Tải danh sách rồi chọn dòng selectSeq (mặc định dòng đầu), như bản gốc. */
  search(selectSeq?: string): void {
    this.loading.set(true);
    this.api.getList(this.searchCodeNo.trim(), this.searchCodeName.trim(), this.searchActivity ?? '').subscribe({
      next: (res) => {
        const list = res.data ?? [];
        this.cpnyId.set(res.cpnyId);
        this.rows.set(list);
        this.loading.set(false);
        const row = list.find((r) => r.seq === selectSeq) ?? list[0];
        if (row) this.select(row);
        else this.add();
      },
      error: () => {
        this.rows.set([]);
        this.loading.set(false);
        this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }

  select(row: CostCenterDto): void {
    this.form = { ...row, start: parseDate(row.startDate), end: parseDate(row.endDate) };
  }

  add(): void {
    this.form = this.emptyForm();
  }

  save(): void {
    if (!this.form.codeNo.trim()) {
      this.message.warning(this.i18n.t('orgCostCenter.msg.pleaseEnterCodeNo', 'Vui lòng nhập Mã chi phí'));
      return;
    }
    const f = this.form;
    const dto: CostCenterDto = {
      seq: f.seq, codeNo: f.codeNo.trim(), codeName: f.codeName, codeEngName: f.codeEngName,
      codeKoreanName: f.codeKoreanName, codeVietnameseName: f.codeVietnameseName,
      startDate: isoToDisplay(toIsoDate(f.start)), endDate: isoToDisplay(toIsoDate(f.end)),
      activity: f.activity, businessScope: f.businessScope, profitCenter: f.profitCenter,
    };
    this.confirm(this.i18n.t('org.title.SAVE_CONFIRM', 'Đồng ý lưu không?'), () => {
      this.saving.set(true);
      this.api.save(dto).subscribe({
        next: (res) => {
          this.saving.set(false);
          this.message.success(res.message);
          this.search(res.seq);
        },
        error: (err) => {
          this.saving.set(false);
          this.message.error(err?.error?.error || this.i18n.t('common.saveFail', 'Lưu thất bại!'));
        },
      });
    });
  }

  remove(): void {
    const seq = this.form.seq;
    if (!seq) {
      this.message.info(this.i18n.t('org.title.SELECT_DELETEDATA', 'Xin chọn dữ liệu cần xóa'));
      return;
    }
    this.confirm(`${this.i18n.t('button.delete.sure', 'Đồng ý xóa không?')} (${this.form.codeNo})`, () => {
      this.api.delete(seq).subscribe({
        next: (res) => {
          this.message.success(res.message);
          this.search();
        },
        error: (err) => this.message.error(err?.error?.error || this.i18n.t('common.deleteFail', 'Xóa thất bại!')),
      });
    });
  }

  updatedBy(row: CostCenterDto): string {
    return row.updatedEmpId ? `[${row.updatedEmpId}]${row.updatedName ?? ''} ${row.updatedIp ?? ''}` : (row.updatedIp ?? '');
  }

  exportExcel(): void {
    if (this.rows().length === 0) {
      this.message.warning(this.i18n.t('common.noData', 'Không có dữ liệu'));
      return;
    }
    const t = (k: string, f: string) => this.i18n.t(k, f);
    const names = this.nameColumns();
    const header = [
      t('common.stt', 'STT'), t('org.title.COST_CENTER_NO', 'Mã chi phí'), ...names.map((c) => t(c.key, c.label)),
      t('org.title.status', 'Trạng thái'), t('org.title.START_DATE', 'Ngày tạo'), t('org.title.END_DATE', 'Ngày kết thúc'),
      t('org.title.UPDATED_IP', 'Người thay đổi'), t('org.title.UPDATE_DATE', 'Thời gian thay đổi'),
    ];
    const body = this.rows().map((r, i) => [
      i + 1, r.codeNo, ...names.map((c) => r[c.field] ?? ''), r.activityName ?? '', r.startDate ?? '', r.endDate ?? '',
      this.updatedBy(r), r.updateDateStr ?? '',
    ]);
    const wb = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(wb, XLSX.utils.aoa_to_sheet([header, ...body]), 'Sheet1');
    XLSX.writeFile(wb, 'cost_center.xlsx');
  }

  private confirm(title: string, onOk: () => void): void {
    this.modal.confirm({
      nzTitle: title,
      nzOkText: this.i18n.t('common.confirm', 'Xác nhận'),
      nzCancelText: this.i18n.t('common.cancel', 'Hủy'),
      nzOnOk: onOk,
    });
  }
}
