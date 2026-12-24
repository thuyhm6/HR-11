import { CommonModule } from '@angular/common';
import { Component, OnInit, computed, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzRadioModule } from 'ng-zorro-antd/radio';
import { NzSpinModule } from 'ng-zorro-antd/spin';
import { NzMessageService } from 'ng-zorro-antd/message';
import { TabService } from '../shell/tab.service';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { DashboardService } from './dashboard.service';
import {
  DashboardAbnormalDetail,
  DashboardApply,
  DashboardApproval,
  DashboardAttEx,
  DashboardHome,
  DashboardNotice,
  DashboardRole,
} from './dashboard.model';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
const I18N_KEYS = [
  'ess.dashboard.attendanceStatus',
  'ess.dashboard.announcement',
  'ess.dashboard.attendance',
  'ess.dashboard.approvalStatus',
  'ess.dashboard.otMore',
  'ess.dashboard.attMore',
  'ess.dashboard.abnormal',
  'ess.dashboard.role.myHome',
  'ess.dashboard.role.coordinator',
  'ess.dashboard.role.management',
  'ess.dashboard.noticeList',
  'ess.dashboard.inTime',
  'ess.dashboard.outTime',
  'ess.dashboard.item',
  'ess.dashboard.quantity',
  'ess.infoApply.check_error_attendance',
  'ess.infoApply.attendance_applicated',
  'ess.infoApply.title.overtimeApply',
  'ess.viewApplyAttenanceBatchInfoList.ApplyAttenanceBatch.b',
  'ess.viewPiciOtAffirmLBatchList.ApplyOTBatch.b',
  'ess.mainPartner.ApplyAttenanceExInfo.b',
  'ess.mainPartner.ApplyAttenanceLeaveInfo.b',
  'ess.mainPartner.ApplyOtInfo.b',
  'ess.affirmApply.title.remark.weishenpi',
  'ess.viewApply.title.notConfirmed',
  'ar.viewAttendanceManagentForSerchInfo.RENSHIYIQUEREN.b',
  'ar.viewitemparameter.title.dayofunit',
  'ar.viewitemparameter.title.xiaoshi',
  'ess.infoApply.NOINFO',
  'ess.infoApply.gonggao',
  'ess.login.GENGDUO.Z',
  'ess.trans.title.viewInfo',
  'common.noData',
  'common.loadFail',
  'common.close',
  'common.stt',
  'common.empId',
  'common.empName',
  'common.deptName',
  'common.date',
  'common.title',
  'common.period',
];

/** Route Angular đích + key/fallback tiêu đề tab - tương ứng các navTabNum(...) trong main_partner.jsp. */
interface TabTarget {
  path: string;
  key: string;
  fallback: string;
}

const TAB = {
  cwaAbnormal: { path: '/cwa-abnormal-apply', key: 'ess.infoApply.check_error_attendance', fallback: 'Xác nhận chấm công' },
  attExBatch: { path: '/attendance-ex-batch-info', key: 'ess.infoApply.check_error_attendance', fallback: 'Xác nhận chấm công' },
  sstLeave: { path: '/sst-apply-attendance', key: 'ess.infoApply.attendance_applicated', fallback: 'Xin nghỉ phép' },
  sstOt: { path: '/sst-ot-apply-info', key: 'ess.infoApply.title.overtimeApply', fallback: 'Xin tăng ca' },
  batchLeave: { path: '/pici-leave-affirm-batch', key: 'ess.viewApplyAttenanceBatchInfoList.ApplyAttenanceBatch.b', fallback: 'Xin nghỉ phép' },
  batchOt: { path: '/pici-ot-affirm-batch', key: 'ess.viewPiciOtAffirmLBatchList.ApplyOTBatch.b', fallback: 'Xin tăng ca' },
  leaveList: { path: '/apply-attendance-info-list', key: 'ess.mainPartner.ApplyAttenanceLeaveInfo.b', fallback: 'Chi tiết nghỉ phép' },
  otList: { path: '/ot-apply-info-list', key: 'ess.mainPartner.ApplyOtInfo.b', fallback: 'Chi tiết tăng ca' },
  abnormalList: { path: '/apply-leave-info-list', key: 'ess.mainPartner.ApplyAttenanceExInfo.b', fallback: 'Chi tiết nghỉ bất thường' },
  approvalEmail: { path: '/view-approval-email', key: 'ess.affirmApply.title.remark.weishenpi', fallback: 'Chưa duyệt' },
} satisfies Record<string, TabTarget>;

/** Số thông báo hiển thị trên khối announcement (begin=0 end=4 ở JSP gốc). */
const NOTICE_PREVIEW = 5;
/** Tiêu đề thông báo dài hơn 28 ký tự thì cắt + "..." (giống JSP gốc). */
const NOTICE_TITLE_MAX = 28;

/**
 * Trang chủ ESS sau khi đăng nhập - bản Angular + NG-ZORRO của login/main_partner.jsp (Hanwha_HTSV).
 * Bố cục giữ nguyên: hàng trên [Banner | Attendance Status | announcement], hàng dưới
 * [Attendance (link nhanh) | Approval Status]. Nội dung từng khối đổi theo vai trò (MyHome /
 * Coordinator / Management) - thay cho bộ chọn role group trên header của bản gốc.
 */
@Component({
  selector: 'app-dashboard',
  standalone: true,
  imports: [TableQuickFilterDirective, CommonModule, FormsModule, NzModalModule, NzTableModule, NzRadioModule, NzSpinModule, TranslatePipe],
  templateUrl: './dashboard.component.html',
  styleUrl: './dashboard.component.css',
})
export class DashboardComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;

  readonly roles = signal<DashboardRole[]>(['MyHome']);
  readonly role = signal<DashboardRole>('MyHome');
  readonly cpnyId = signal<string>('');
  readonly loading = signal(false);
  readonly home = signal<DashboardHome | null>(null);

  readonly attendanceStatus = computed<DashboardAttEx[]>(() => this.home()?.attendanceStatus ?? []);
  readonly approvalStatus = computed<DashboardApply[]>(() => this.home()?.approvalStatus ?? []);
  readonly approvalManage = computed<DashboardApproval[]>(() => this.home()?.approvalManage ?? []);
  readonly notices = computed<DashboardNotice[]>(() => this.home()?.notices ?? []);
  readonly noticePreview = computed<DashboardNotice[]>(() => this.notices().slice(0, NOTICE_PREVIEW));

  // Popup xem 1 thông báo
  readonly noticeVisible = signal(false);
  readonly noticeSelected = signal<DashboardNotice | null>(null);
  // Popup "Xem thêm" toàn bộ thông báo
  readonly noticeListVisible = signal(false);
  // Popup chi tiết bất thường / nghỉ phép / tăng ca (Management)
  readonly detailVisible = signal(false);
  readonly detailLoading = signal(false);
  readonly detailRows = signal<DashboardAbnormalDetail[]>([]);

  constructor(
    private readonly api: DashboardService,
    private readonly tabs: TabService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
    this.api.getRoles().subscribe({
      next: (res) => {
        // Dashboard chỉ hiển thị vai trò Cá nhân (MyHome) - bỏ bộ chọn Cá nhân/Điều phối/Quản lý.
        // roles giữ 1 phần tử nên thanh chọn vai trò trên template (roles().length > 1) tự ẩn.
        this.roles.set(['MyHome']);
        this.cpnyId.set(res.cpnyId ?? '');
        this.loadHome();
      },
      error: () => this.loadHome(),
    });
  }

  onRoleChange(role: DashboardRole): void {
    this.role.set(role);
    this.loadHome();
  }

  roleLabel(role: DashboardRole): string {
    switch (role) {
      case 'Coordinator':
        return this.i18n.t('ess.dashboard.role.coordinator', 'Điều phối');
      case 'Management':
        return this.i18n.t('ess.dashboard.role.management', 'Quản lý');
      default:
        return this.i18n.t('ess.dashboard.role.myHome', 'Cá nhân');
    }
  }

  private loadHome(): void {
    this.loading.set(true);
    this.api.getHome(this.role()).subscribe({
      next: (data) => {
        this.home.set(data);
        if (data?.cpnyId) this.cpnyId.set(data.cpnyId);
        this.loading.set(false);
      },
      error: () => {
        this.home.set(null);
        this.loading.set(false);
        this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }

  // ---------------------------------------------------------------- điều hướng tab

  private open(target: TabTarget): void {
    this.tabs.openTab(target.path, this.i18n.t(target.key, target.fallback), 'route');
  }

  /** Mũi tên tiêu đề khối Attendance Status. */
  openAttendanceStatusMore(): void {
    if (this.role() === 'Coordinator') this.open(TAB.attExBatch);
    else if (this.role() === 'MyHome') this.open(TAB.cwaAbnormal);
  }

  /** Click 1 dòng Attendance Status. */
  onAttendanceStatusClick(row: DashboardAttEx): void {
    if (this.role() === 'Management') {
      this.openDetail(row);
    } else if (this.role() === 'Coordinator') {
      this.open(TAB.attExBatch);
    } else {
      this.open(TAB.cwaAbnormal);
    }
  }

  openSstLeave(): void {
    this.open(TAB.sstLeave);
  }

  openSstOt(): void {
    this.open(TAB.sstOt);
  }

  openBatchLeave(): void {
    this.open(TAB.batchLeave);
  }

  openBatchOt(): void {
    this.open(TAB.batchOt);
  }

  openOtList(): void {
    this.open(TAB.otList);
  }

  openLeaveList(): void {
    this.open(TAB.leaveList);
  }

  openAbnormalList(): void {
    this.open(TAB.abnormalList);
  }

  openApprovalEmail(): void {
    this.open(TAB.approvalEmail);
  }

  /** Click 1 dòng Approval Status (MyHome / Coordinator) - mở trang danh sách theo loại đơn. */
  onApplyClick(row: DashboardApply): void {
    const coor = this.role() === 'Coordinator';
    if (row.typeNo === '21') this.open(coor ? TAB.batchLeave : TAB.leaveList);
    else if (row.typeNo === '31') this.open(coor ? TAB.batchOt : TAB.otList);
    else if (row.typeNo === '218197' && !coor) this.open(TAB.abnormalList);
  }

  // ---------------------------------------------------------------- hiển thị

  /** "x Ngày y Tiếng" cho đơn nghỉ phép - đúng công thức fmt:formatNumber ở JSP gốc. */
  leaveLengthText(row: DashboardApply): string {
    const len = parseFloat(row.applyLength ?? '') || 0;
    const dayHours = parseFloat(row.dayHours ?? '') || 0;
    const hourUnit = this.i18n.t('ar.viewitemparameter.title.xiaoshi', 'Tiếng');
    if (dayHours <= 0) return `${len} ${hourUnit}`;
    const remain = parseFloat((len % dayHours).toFixed(2));
    if (len >= dayHours) {
      const days = Math.floor(len / dayHours);
      return `${days} ${this.i18n.t('ar.viewitemparameter.title.dayofunit', 'Ngày')} ${remain} ${hourUnit}`;
    }
    return `${remain} ${hourUnit}`;
  }

  confirmText(row: DashboardApply): string {
    return row.confirmFlag === '0'
      ? this.i18n.t('ess.viewApply.title.notConfirmed', 'Chưa xác nhận')
      : this.i18n.t('ar.viewAttendanceManagentForSerchInfo.RENSHIYIQUEREN.b', 'Đã xác nhận');
  }

  attendanceText(row: DashboardAttEx): string {
    return this.role() === 'MyHome' ? row.itemName ?? '' : `${row.itemName ?? ''}(${row.empNum ?? 0})`;
  }

  shortTitle(title?: string): string {
    if (!title) return '';
    return title.length > NOTICE_TITLE_MAX ? `${title.substring(0, NOTICE_TITLE_MAX)}...` : title;
  }

  // ---------------------------------------------------------------- popup

  openNotice(notice: DashboardNotice): void {
    this.noticeSelected.set(notice);
    this.noticeVisible.set(true);
  }

  openNoticeList(): void {
    this.noticeListVisible.set(true);
  }

  private openDetail(row: DashboardAttEx): void {
    if (!row.arDateStr || !row.itemType) return;
    this.detailRows.set([]);
    this.detailVisible.set(true);
    this.detailLoading.set(true);
    // Bản gốc truyền ITEM_NO=${item.item.ITEM_NO} (luôn rỗng) -> chỉ lọc theo ngày + nhóm item; giữ nguyên.
    this.api.getAbnormalDetail(row.arDateStr, row.itemType).subscribe({
      next: (rows) => {
        this.detailRows.set(rows ?? []);
        this.detailLoading.set(false);
      },
      error: () => {
        this.detailLoading.set(false);
        this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }
}
