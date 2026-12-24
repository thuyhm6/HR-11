import { Component, computed, effect, input, signal } from '@angular/core';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzTabsModule } from 'ng-zorro-antd/tabs';
import * as XLSX from 'xlsx';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { exportCell } from '../shared/excel-export.util';
import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { OrgTreeListRow } from './view-common-org-tree-info.model';
import { OrgTreeListApi, ViewCommonOrgTreeInfoService } from './view-common-org-tree-info.service';

interface PanelColumn {
  field: string;
  key: string;
  label: string;
  width: string;
}

interface PanelTab {
  api: OrgTreeListApi;
  key: string;
  label: string;
  columns: PanelColumn[];
  /** Tên file .xlsx - không khai báo thì tab không có nút xuất (đúng bản gốc). */
  exportName?: string;
}

const col = (field: string, key: string, label: string, width: number): PanelColumn => ({ field, key, label, width: `${width}px` });

const DEPT = col('deptName', 'org.title.dept', 'Phòng ban', 200);
const DEPT_ID = col('deptNo', 'org.title.DEPT_ID', 'ID phòng ban', 130);
const EMP_ID = col('empId', 'org.title.EMPID', 'Mã nhân viên', 120);
const COST_CENTER = [
  col('costCenter', 'org.title.COST_CENTER_ID.Z', 'ID mã chi phí', 120),
  col('costCenterName', 'org.title.COST_CENTER', 'Mã chi phí', 160),
];

/** Kiểm tra thay đổi (viewChangeInfoList). */
const CHANGE_TABS: PanelTab[] = [
  {
    api: 'change/depts', key: 'org.title.ORG_INFO', label: 'Thông tin tổ chức',
    columns: [
      DEPT_ID, DEPT,
      col('deptType', 'org.title.DEPT_TYPE', 'Loại tổ chức', 120),
      ...COST_CENTER,
      col('headDepartment', 'org.title.MINISTER', 'Trưởng phòng', 200),
    ],
  },
  {
    api: 'change/emps', key: 'org.title.PERSON_INFO', label: 'Thông tin cá nhân',
    columns: [
      DEPT,
      col('localName', 'org.title.LOCAL_NAME', 'Họ tên', 170),
      col('empOfficeName', 'org.title.EMP_OFFICE_NAME', 'Trạng thái', 110),
      EMP_ID,
      col('postGradeName', 'org.title.POST_GRADE_NAME', 'Chức vụ', 120),
      col('headDepartment', 'hrm.empinfo.HEAD_DEPARTMENT', 'Trưởng phòng', 200),
      col('businessName', 'hrm.empinfo.MAIN_BUSINESS_NAME', 'Công việc', 140),
      ...COST_CENTER,
    ],
  },
];

/** Lý lịch tổ chức (viewOrgChangePanel). */
const HISTORY_TABS: PanelTab[] = [
  {
    api: 'history/depts', key: 'org.title.dept', label: 'Phòng ban', exportName: 'org_dept_history',
    columns: [
      col('changeDate', 'org.title.DATE', 'Thời gian', 110),
      col('experienceTypeName', 'org.title.EXPERIENCE_TYPE', 'Phân loại', 130),
      DEPT_ID, DEPT,
      col('localName', 'org.title.MINISTER', 'Trưởng phòng', 170),
    ],
  },
  {
    api: 'history/managers', key: 'org.title.DEPT_MANAGEE', label: 'Trưởng phòng', exportName: 'org_manager_history',
    columns: [
      col('changeDate', 'org.title.STARTDATE', 'Ngày bắt đầu', 110),
      DEPT_ID, DEPT,
      col('localName', 'org.title.MINISTER', 'Trưởng phòng', 170),
      EMP_ID,
      col('empOfficeName', 'org.title.OFFICE_NAME', 'Trạng thái', 110),
    ],
  },
];

/** Panel 2 tab chỉ đọc bên phải cây - dùng chung cho viewChangeInfoList và viewOrgChangePanel. */
@Component({
  selector: 'app-org-tree-list-panel',
  standalone: true,
  imports: [NzButtonModule, NzTableModule, NzTabsModule, TableQuickFilterDirective, TranslatePipe],
  templateUrl: './org-tree-list-panel.component.html',
})
export class OrgTreeListPanelComponent {
  readonly mode = input.required<'change' | 'history'>();
  readonly resumeNo = input.required<string | null>();
  readonly deptNo = input.required<string>();

  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;
  readonly tabs = computed(() => (this.mode() === 'change' ? CHANGE_TABS : HISTORY_TABS));
  readonly tabIndex = signal(0);
  readonly tab = computed(() => this.tabs()[this.tabIndex()]);
  readonly rows = signal<OrgTreeListRow[]>([]);
  readonly loading = signal(false);

  constructor(
    private readonly api: ViewCommonOrgTreeInfoService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
  ) {
    void this.i18n.loadKeys([
      ...[...CHANGE_TABS, ...HISTORY_TABS].flatMap((t) => [t.key, ...t.columns.map((c) => c.key)]),
      'org.title.exportLOtImportExcel', 'common.stt', 'common.noData', 'common.totalRows', 'common.loadFail',
    ]);

    // Đổi phiên bản / phòng ban / tab đều tải lại; giữ nguyên tab đang mở khi chọn phòng ban khác (như bản gốc).
    effect((onCleanup) => {
      const { api } = this.tab();
      const resumeNo = this.resumeNo();
      const deptNo = this.deptNo();
      this.rows.set([]);
      this.loading.set(!!resumeNo);
      if (!resumeNo) return;
      const sub = this.api.getList(api, resumeNo, deptNo).subscribe({
        next: (list) => {
          this.rows.set(list ?? []);
          this.loading.set(false);
        },
        error: () => {
          this.loading.set(false);
          this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
        },
      });
      onCleanup(() => sub.unsubscribe());
    });
  }

  exportExcel(): void {
    const { columns, exportName } = this.tab();
    if (this.rows().length === 0) {
      this.message.warning(this.i18n.t('common.noData', 'Không có dữ liệu'));
      return;
    }
    const header = [this.i18n.t('common.stt', 'STT'), ...columns.map((c) => this.i18n.t(c.key, c.label))];
    const body = this.rows().map((r, i) => [i + 1, ...columns.map((c) => exportCell(c.field, r[c.field] ?? ''))]);
    const wb = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(wb, XLSX.utils.aoa_to_sheet([header, ...body]), 'Sheet1');
    XLSX.writeFile(wb, `${exportName}.xlsx`);
  }
}
