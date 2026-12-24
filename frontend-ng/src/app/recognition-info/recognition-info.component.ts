import { CommonModule, formatDate } from '@angular/common';
import { Component, DestroyRef, OnInit, computed, inject, signal } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { FormsModule } from '@angular/forms';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzAlertModule } from 'ng-zorro-antd/alert';
import { NzAutocompleteModule } from 'ng-zorro-antd/auto-complete';
import { NzMessageService } from 'ng-zorro-antd/message';
import * as XLSX from 'xlsx';
import { I18nService } from '../i18n/i18n.service';
import { EmpHandoffService } from '../shared/emp-handoff.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { CodeItem, EmployeeOption, HrRewardDto, RewardSavePayload } from './recognition-info.model';
import { RecognitionInfoService } from './recognition-info.service';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { EmpKeywordInputComponent } from '../shared/emp-keyword-input/emp-keyword-input.component';
import { empIdCell } from '../shared/excel-export.util';
import { isoToDisplay } from '../shared/iso-date.util';
import { RowSelection } from '../shared/row-selection';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
/** Các key message.properties dùng trong trang này - đều đã có sẵn (hrm.empinfo.reward.* dành riêng
 *  cho trang này, cộng các key chung), tải trước 1 lần ở ngOnInit (xem I18nService). */
const I18N_KEYS = [
  'common.search.empIdOrName',
  'common.stt', 'common.empId', 'common.empName', 'common.deptName', 'common.addNew', 'evsParam.js.selectRow',
  'common.delete', 'common.save', 'common.close', 'common.confirm', 'common.cancel', 'common.yes', 'common.no',
  'common.placeholder.select', 'common.saveSuccess', 'common.saveFail', 'common.deleteSuccess', 'common.deleteFail',
  'common.loadFail', 'common.noData', 'common.totalRows', 'common.placeholder.enterEmpId', 'common.placeholder.enterEmpName',
  'essDept.search', 'essDept.clearFilter', 'essDept.exportExcel', 'hrm.empinfo.workexp.selectEmp',
  'hrm.empinfo.reward.addTitle', 'hrm.empinfo.reward.editTitle', 'hrm.empinfo.reward.employee',
  'hrm.empinfo.reward.rewardType', 'hrm.empinfo.reward.rewardDate', 'hrm.empinfo.reward.rewardCnpy',
  'hrm.empinfo.reward.reward', 'hrm.empinfo.reward.rewardTypeCode', 'hrm.empinfo.reward.rewardPayDate',
  'hrm.empinfo.reward.personnelCardInquiry', 'hrm.empinfo.reward.payAppearIsnot', 'hrm.empinfo.reward.lineId',
  'hrm.empinfo.reward.otherType', 'hrm.empinfo.reward.remarks', 'hrm.empinfo.reward.searchType',
  'hrm.empinfo.reward.colDate', 'hrm.empinfo.reward.colCnpy', 'hrm.empinfo.reward.colReward',
  'hrm.empinfo.reward.confirmDelete', 'hrm.empinfo.reward.pleaseSelectEmp',
];

/** SY_CODE cha của Loại hình khen thưởng (giống recognitionSearch.jsp bản gốc). */
const REWARD_TYPE_PARENT_CODE = '14014334';

interface RewardForm {
  rewardNo: number | null;
  personId: string;
  empId: string;
  localName: string;
  deptName: string;
  rewardType: string | null;
  rewardDate: Date | null;
  rewardCnpy: string;
  reward: string;
  rewardTypeCode: string;
  rewardPayDate: Date | null;
  personnelCardInquiry: string;
  payAppearIsnot: string;
  lineId: string;
  otherType: string;
  remarks: string;
}

const EMPTY_FORM: RewardForm = {
  rewardNo: null, personId: '', empId: '', localName: '', deptName: '', rewardType: null,
  rewardDate: null, rewardCnpy: '', reward: '', rewardTypeCode: '', rewardPayDate: null,
  personnelCardInquiry: 'N', payAppearIsnot: 'N', lineId: '', otherType: '', remarks: '',
};

/**
 * Bản Angular của hrm/empinfo/recognitionSearch.html (Thymeleaf + jQuery DataTables) - quản lý khen
 * thưởng của nhân viên (bảng hr_reward). Gọi lại nguyên API JSON đã có sẵn ở HrEmpinfoController (xem
 * RecognitionInfoService) - không đổi backend. Dùng nz-table (phân trang client-side, đúng hành vi
 * DataTables gốc: BE trả toàn bộ danh sách theo bộ lọc, không phân trang server, tham khảo
 * ManageEmpPositionInfoComponent) thay cho jQuery DataTables; nz-modal thay modal Bootstrap;
 * nz-autocomplete thay cho EmployeeSearchModal jQuery toàn cục (giống các trang empinfo khác đã
 * migrate) - mapper update() có cập nhật PERSON_ID nên form cho đổi nhân viên cả khi sửa. Không có
 * field nào được BE resolve tên qua GET_GLOBAL_NAME (xem HrRewardMapper.xml) nên giữ nguyên text input
 * như bản gốc. rewardDate/
 * rewardPayDate là LocalDate nên dùng nz-date-picker (khác educationSearch: startDate/endDate ở đó là
 * String "YYYYMMDD"). Bản gốc chưa làm xuất Excel (nút "Xuất Excel" chỉ alert "đang phát triển") - nay
 * làm luôn client-side bằng xlsx (SheetJS) theo đúng quy ước xuất .xlsx của các trang khác (xem
 * CLAUDE.md), không giữ placeholder cũ.
 */
@Component({
  selector: 'app-recognition-info',
  standalone: true,
  imports: [TableQuickFilterDirective, EmpKeywordInputComponent, 
    CommonModule,
    FormsModule,
    NzTableModule,
    NzCardModule,
    NzInputModule,
    NzSelectModule,
    NzDatePickerModule,
    NzButtonModule,
    NzModalModule,
    NzAlertModule,
    NzAutocompleteModule,
    TranslatePipe,
  ],
  templateUrl: './recognition-info.component.html',
  styleUrl: './recognition-info.component.css',
})
export class RecognitionInfoComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;

  readonly rows = signal<HrRewardDto[]>([]);
  readonly loading = signal(false);
  pageIndex = 1;
  pageSize = 25;
  readonly errorMessage = signal<string | null>(null);

  searchEmpId = '';
  searchLocalName = '';
  searchRewardType: string | null = null;

  readonly rewardTypeOptions = signal<CodeItem[]>([]);
  /** Loại hình trên form: thêm giá trị hiện tại nếu không có trong danh mục (dữ liệu cũ lưu thẳng tên). */
  readonly formRewardTypes = signal<CodeItem[]>([]);

  readonly modalVisible = signal(false);
  readonly saving = signal(false);
  readonly isNew = signal(true);
  readonly modalTitle = computed(() =>
    this.isNew()
      ? this.i18n.t('hrm.empinfo.reward.addTitle', 'Thêm mới khen thưởng')
      : this.i18n.t('hrm.empinfo.reward.editTitle', 'Cập nhật khen thưởng'),
  );
  form: RewardForm = { ...EMPTY_FORM };

  empKeyword = '';
  readonly empOptions = signal<EmployeeOption[]>([]);
  private empSearchTimer?: ReturnType<typeof setTimeout>;

  readonly deleteVisible = signal(false);
  readonly deleting = signal(false);
  /** Các dòng đã tick - dùng cho nút Xóa. */
  readonly selection = new RowSelection<HrRewardDto>((r) => r.rewardNo);
  /** Dòng đang sửa (null = thêm mới). */
  private editingRow: HrRewardDto | null = null;

  private readonly destroyRef = inject(DestroyRef);
  private readonly handoff = inject(EmpHandoffService);

  constructor(
    private readonly api: RecognitionInfoService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
    this.api.getCodeList(REWARD_TYPE_PARENT_CODE).subscribe((list) => this.rewardTypeOptions.set(list ?? []));
    // Mở từ nút "Cập nhật" / "Thẻ nhân sự" của trang Tổng hợp thông tin nhân viên -> tìm sẵn nhân viên đó
    this.handoff.receive('/recognition-info').pipe(takeUntilDestroyed(this.destroyRef)).subscribe((emp) => {
      this.searchEmpId = emp.empId;
      this.searchLocalName = '';
      this.searchRewardType = null;
      this.search();
    });
  }

  search(): void {
    this.loading.set(true);
    this.errorMessage.set(null);
    this.api
      .search({ empId: this.searchEmpId, localName: this.searchLocalName, rewardType: this.searchRewardType ?? '' })
      .subscribe({
        next: (rows) => {
          this.rows.set(rows ?? []);
          this.selection.clear();
          this.loading.set(false);
        },
        error: () => {
          this.errorMessage.set(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
          this.rows.set([]);
          this.loading.set(false);
        },
      });
  }

  clearSearch(): void {
    this.pageIndex = 1;
    this.searchEmpId = '';
    this.searchLocalName = '';
    this.searchRewardType = null;
    this.search();
  }

  // ==================== Modal Thêm mới / Cập nhật ====================

  openAddModal(): void {
    this.isNew.set(true);
    this.editingRow = null;
    this.formRewardTypes.set(this.rewardTypeOptions());
    this.form = { ...EMPTY_FORM };
    this.empKeyword = '';
    this.empOptions.set([]);
    this.modalVisible.set(true);
  }

  openEditModal(row: HrRewardDto): void {
    this.isNew.set(false);
    this.editingRow = row;
    const types = this.rewardTypeOptions();
    this.formRewardTypes.set(
      !row.rewardType || types.some((c) => c.codeNo === row.rewardType)
        ? types
        : [{ codeNo: row.rewardType, codeName: row.rewardTypeName }, ...types],
    );
    this.form = {
      rewardNo: row.rewardNo,
      personId: row.personId,
      empId: row.empId || '',
      localName: row.localName || '',
      deptName: row.deptName || '',
      rewardType: row.rewardType || null,
      rewardDate: row.rewardDate ? new Date(row.rewardDate) : null,
      rewardCnpy: row.rewardCnpy || '',
      reward: row.reward || '',
      rewardTypeCode: row.rewardTypeCode || '',
      rewardPayDate: row.rewardPayDate ? new Date(row.rewardPayDate) : null,
      personnelCardInquiry: row.personnelCardInquiry || 'N',
      payAppearIsnot: row.payAppearIsnot || 'N',
      lineId: row.lineId || '',
      otherType: row.otherType || '',
      remarks: row.remarks || '',
    };
    this.empKeyword = `${this.form.empId} - ${this.form.localName}`;
    this.empOptions.set([]);
    this.modalVisible.set(true);
  }

  closeModal(): void {
    this.modalVisible.set(false);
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

  onEmpSelected(option: EmployeeOption): void {
    this.form.personId = option.personId;
    this.form.empId = option.empId;
    this.form.localName = option.localName;
    this.form.deptName = option.deptName;
    this.empKeyword = `${option.empId} - ${option.localName}`;
    this.empOptions.set([]);
  }

  saveForm(): void {
    if (!this.form.personId) {
      this.message.warning(this.i18n.t('hrm.empinfo.reward.pleaseSelectEmp', 'Vui lòng chọn nhân viên'));
      return;
    }
    const payload: RewardSavePayload = {
      // Giữ nguyên các cột không có trên form (mapper update() ghi đè toàn bộ cột)
      ...this.editingRow,
      rewardNo: this.form.rewardNo,
      personId: this.form.personId,
      rewardType: this.form.rewardType ?? '',
      rewardDate: this.formatYmd(this.form.rewardDate),
      rewardCnpy: this.form.rewardCnpy,
      reward: this.form.reward,
      rewardTypeCode: this.form.rewardTypeCode,
      rewardPayDate: this.formatYmd(this.form.rewardPayDate),
      personnelCardInquiry: this.form.personnelCardInquiry,
      payAppearIsnot: this.form.payAppearIsnot,
      lineId: this.form.lineId,
      otherType: this.form.otherType,
      remarks: this.form.remarks,
    };
    this.saving.set(true);
    this.api.save(payload).subscribe({
      next: () => {
        this.saving.set(false);
        this.modalVisible.set(false);
        this.message.success(this.i18n.t('common.saveSuccess', 'Lưu thành công!'));
        this.search();
      },
      error: (err) => {
        this.saving.set(false);
        const msg = err?.error?.error || this.i18n.t('common.saveFail', 'Lưu thất bại!');
        this.message.error(msg);
      },
    });
  }

  // ==================== Xóa ====================

  openDeleteConfirm(): void {
    if (!this.selection.count()) {
      this.message.warning(this.i18n.t('evsParam.js.selectRow', 'Vui lòng chọn ít nhất một dòng để xóa.'));
      return;
    }
    this.deleteVisible.set(true);
  }

  closeDeleteConfirm(): void {
    this.deleteVisible.set(false);
  }

  confirmDelete(): void {
    const total = this.selection.count();
    this.deleting.set(true);
    this.selection.deleteAll((id) => this.api.delete(id)).subscribe((failed) => {
      this.deleting.set(false);
      this.deleteVisible.set(false);
      if (failed) {
        this.message.error(`${this.i18n.t('common.deleteFail', 'Xóa thất bại!')} (${failed}/${total})`);
      } else {
        this.message.success(this.i18n.t('common.deleteSuccess', 'Xóa thành công!'));
      }
      this.search();
    });
  }

  // ==================== Xuất Excel ====================

  /** Xuất excel client-side (bản gốc chưa làm - nút chỉ alert "đang phát triển") - dùng thư viện xlsx
   *  (SheetJS) để tạo đúng file .xlsx nhị phân (xem CLAUDE.md). */
  exportExcel(): void {
    const headers = [
      this.i18n.t('common.stt', 'STT'),
      this.i18n.t('common.empId', 'Mã NV'),
      this.i18n.t('common.empName', 'Họ tên'),
      this.i18n.t('common.deptName', 'Phòng ban'),
      this.i18n.t('hrm.empinfo.reward.rewardType', 'Loại hình'),
      this.i18n.t('hrm.empinfo.reward.colDate', 'Ngày KT'),
      this.i18n.t('hrm.empinfo.reward.colCnpy', 'Cơ quan KT'),
      this.i18n.t('hrm.empinfo.reward.colReward', 'Phần thưởng'),
      this.i18n.t('hrm.empinfo.reward.remarks', 'Ghi chú'),
    ];
    const dataRows = this.rows().map((r, i) => [
      i + 1, empIdCell(r.empId), r.localName, r.deptName, r.rewardTypeName, isoToDisplay(r.rewardDate), r.rewardCnpy, r.reward, r.remarks,
    ]);

    const worksheet = XLSX.utils.aoa_to_sheet([headers, ...dataRows]);
    const workbook = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(workbook, worksheet, 'DanhSach');
    XLSX.writeFile(workbook, 'recognition_info_list.xlsx');
  }

  private formatYmd(d: Date | null): string | null {
    return d ? formatDate(d, 'yyyy-MM-dd', 'vi') : null;
  }
}
