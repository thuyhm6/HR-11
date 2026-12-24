import { CommonModule } from '@angular/common';
import { Component, OnInit, computed, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzTabsModule } from 'ng-zorro-antd/tabs';
import { NzCheckboxModule } from 'ng-zorro-antd/checkbox';
import { NzSpinModule } from 'ng-zorro-antd/spin';
import { NzMessageService } from 'ng-zorro-antd/message';
import { AuthService } from '../auth/auth.service';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { TabService } from '../shell/tab.service';
import { resolveEmpPhotoUrl } from '../manage-emp-position-info/emp-position-detail-modal.component';
import { VpiEmployee, VpiInfo, VpiTabData, VpiTabKey } from './view-personal-info.model';
import { ViewPersonalInfoService } from './view-personal-info.service';
import { EmpHandoffService } from '../shared/emp-handoff.service';
import { EmpKeywordInputComponent } from '../shared/emp-keyword-input/emp-keyword-input.component';
import { VpiPopup } from './vpi-edit.model';
import { VpiProfileModalComponent } from './vpi-profile-modal.component';
import { VpiRecordModalComponent } from './vpi-record-modal.component';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
/** Các key messages*.properties dùng trong trang - tải trước 1 lần ở ngOnInit. */
const I18N_KEYS = [
  'common.search', 'common.update', 'common.loadFail', 'common.empId', 'common.empName', 'common.deptName',
  'common.noData', 'common.year', 'common.month', 'common.remark',
  'empSearch.title', 'empSearch.col.no',
  'epi.section.basicInfo', 'epi.section.workInfo', 'epi.section.hrDecision', 'epi.section.address',
  'epi.section.family', 'epi.section.emergency',
  'epi.field.fullName', 'epi.field.position', 'epi.field.dob', 'epi.field.age', 'epi.field.birthPlace',
  'epi.field.gender', 'epi.field.maritalStatus', 'epi.field.weddingDate', 'epi.field.ethnicity', 'epi.field.houseTp',
  'epi.field.homePhone', 'epi.field.companyPhone', 'epi.field.phone', 'epi.field.residence', 'epi.field.existSingle',
  'epi.field.email', 'epi.field.companyEmail', 'epi.field.nationality', 'epi.field.idcardNo', 'epi.field.idcardDate',
  'epi.field.issuingAuthority', 'epi.field.cvUpdateStatus', 'epi.field.education', 'epi.field.religion',
  'epi.field.politicalStatus', 'epi.field.militaryService', 'epi.field.disability', 'epi.field.addressType',
  'epi.field.effectiveDate', 'epi.field.address', 'epi.field.relationship', 'epi.field.primaryContact',
  'epi.field.period', 'epi.field.decision', 'epi.field.reason', 'epi.field.work', 'epi.field.cpnyName',
  'epi.field.startDate', 'epi.field.endDate', 'epi.field.resignReason',
  'vpi.msg.selectEmployeeHint', 'vpi.msg.empNotFound', 'vpi.field.searchKey', 'vpi.btn.personnelCard',
  'vpi.field.title', 'vpi.field.costCenter', 'vpi.field.shift', 'vpi.field.empType', 'vpi.field.headDept',
  'vpi.field.status', 'vpi.field.experience', 'vpi.field.workTime', 'vpi.section.personalInfo', 'vpi.field.singId',
  'vpi.field.phone2', 'vpi.field.famCompany', 'vpi.tab.ability', 'vpi.tab.reward', 'vpi.tab.special',
  'vpi.tab.document', 'vpi.section.workProcess', 'vpi.field.monthSalary', 'vpi.section.education',
  'vpi.field.school', 'vpi.field.major', 'vpi.field.entryDate', 'vpi.field.graduationDate',
  'vpi.section.qualification', 'vpi.field.certificate', 'vpi.field.certLevel', 'vpi.field.expireDate',
  'vpi.field.certNo', 'vpi.section.language', 'vpi.field.language', 'vpi.field.general', 'vpi.field.speaking',
  'vpi.field.reading', 'vpi.field.writing', 'vpi.section.training', 'vpi.field.trainPlace', 'vpi.field.trainType',
  'vpi.field.trainCourse', 'vpi.field.trainForm', 'vpi.field.beginDate', 'vpi.field.finishDate', 'vpi.field.result',
  'vpi.section.reward', 'vpi.field.reward', 'vpi.field.rewardDate', 'vpi.field.rewardUnit', 'vpi.field.bonus',
  'vpi.section.punishment', 'vpi.field.punishDate', 'vpi.field.punishCode', 'vpi.field.releaseDate',
  'vpi.field.punishUnit', 'vpi.field.paycutStart', 'vpi.field.paycutEnd', 'vpi.field.createDate',
  'vpi.field.infoCode', 'vpi.field.subject', 'vpi.field.changedBy', 'vpi.field.changedDate', 'vpi.field.docName',
  'vpi.field.docNo', 'vpi.unit.age',
  // Popup "Cập nhật"
  'common.save', 'common.cancel', 'common.close', 'common.addNew', 'common.edit', 'common.delete', 'common.export',
  'common.yes', 'common.no', 'common.required', 'common.saveSuccess', 'common.saveFail', 'common.deleteSuccess',
  'common.deleteFail', 'hrm.empinfo.SAVE_CONFIRM', 'hrm.empinfo.ENGLISH_NAME', 'hrm.empinfo.UPDATED_BY',
  'hrm.empinfo.Whether_basic_language', 'hrm.empinfo.upload', 'hrm.recruitManage.ATTACHED_FILE',
  'hrm.alert.empinfo.Sure.delete', 'hr.enpinfo.title.EMP.PROBATION_END_DATE', 'hrm.contract.content',
  'ess.empInfo.start_date', 'ess.empInfo.end_date', 'ar.alert.message.viewArAnnualStandard.choosedelete',
  'edu.common.msg.uploadFail', 'edu.courseApply.msg.noPermission',
];

/** Ảnh mặc định của dự án (giống AppShell/OrgChart) khi nhân viên chưa có ảnh hoặc ảnh lỗi. */
const VPI_DEFAULT_PHOTO = '/assets/images/users/dummy-avatar.jpg';

/** Thứ tự tab - giống menuThirdList của trang gốc (tab "Thông tin đánh giá" bản gốc đã ẩn nên bỏ). */
const TAB_ORDER: VpiTabKey[] = ['basic', 'work', 'ability', 'reward', 'special', 'document'];

/**
 * Nút "Cập nhật" của từng khối: bản gốc mở trang sửa theo PERSON_ID (viewEmergencyAddress, viewFamily...). Khối đã có
 * trang quản lý Angular -> mở tab đó và tìm sẵn nhân viên đang xem (EmpHandoffService). Các khối còn lại (thông tin cơ
 * bản, cá nhân, ngoại ngữ, hạng mục đặc biệt, bằng cấp) sửa trong popup ngay trên trang (VpiPopup).
 */
const EDIT_ROUTES = {
  emergency: { path: '/emergency-address-info', key: 'epi.section.emergency', fb: 'Người liên hệ khẩn cấp' },
  address: { path: '/address-info', key: 'epi.section.address', fb: 'Loại địa chỉ' },
  family: { path: '/family-info', key: 'epi.section.family', fb: 'Thông tin gia đình' },
  startPoint: { path: '/view-start-point', key: 'epi.section.hrDecision', fb: 'Quyết định nhân sự' },
  experience: { path: '/work-experience-info', key: 'vpi.section.workProcess', fb: 'Quá trình làm việc' },
  education: { path: '/education-info', key: 'vpi.section.education', fb: 'Thông tin giáo dục' },
  qualification: { path: '/manage-qualification-info', key: 'vpi.section.qualification', fb: 'Thông tin chứng chỉ' },
  reward: { path: '/recognition-info', key: 'vpi.section.reward', fb: 'Thông tin khen thưởng' },
  punishment: { path: '/punishment-info', key: 'vpi.section.punishment', fb: 'Thông tin kỷ luật' },
} as const;
export type VpiEditKey = keyof typeof EDIT_ROUTES;

/**
 * Tổng hợp thông tin nhân viên - bản Angular của hrm/empinfo/viewPersonalInfo.jsp (dự án HTSV, giữ layout
 * nhánh cpnyId = HTSV). Gồm: ô tìm nhân viên (Enter/kính lúp, 1 kết quả thì chọn luôn, nhiều kết quả mở
 * modal chọn - thay popup viewEmpInfoListTanchu), khối "Thông tin cơ bản" có ảnh, và 6 tab dữ liệu. Mở trang
 * mặc định xem chính user đăng nhập; nút "Cập nhật" chỉ hiện với nhóm quyền HR (info.canEdit từ backend). Khác bản gốc: tab chỉ tải dữ liệu khi được mở lần đầu (bản gốc chạy toàn bộ ~15 câu SQL mỗi lần).
 */
@Component({
  selector: 'app-view-personal-info',
  standalone: true,
  imports: [TableQuickFilterDirective, EmpKeywordInputComponent, 
    CommonModule, FormsModule, NzTableModule, NzInputModule, NzButtonModule, NzModalModule, NzTabsModule,
    NzCheckboxModule, NzSpinModule, TranslatePipe, VpiProfileModalComponent, VpiRecordModalComponent,
  ],
  templateUrl: './view-personal-info.component.html',
  styleUrl: './view-personal-info.component.css',
})
export class ViewPersonalInfoComponent implements OnInit {
  keyword = '';
  private requestedPersonId: string | null = null;
  readonly searching = signal(false);

  readonly info = signal<VpiInfo | null>(null);
  readonly infoLoading = signal(false);
  readonly photoUrl = computed(() => resolveEmpPhotoUrl(this.info()?.photoPath) ?? VPI_DEFAULT_PHOTO);
  /** Dòng tóm tắt cạnh ô tìm kiếm - bản gốc jzTitle(): Tên / Mã NV / Chức vụ / Mã chi phí / Trạng thái. */
  readonly summaryTitle = computed(() => {
    const i = this.info();
    if (!i) return '';
    return [i.localName, i.empId, i.postGradeNoName, i.costCenterName, i.empOfficeName].filter((v) => !!v).join(' / ');
  });

  readonly selectedTabIndex = signal(0);
  readonly tabData = signal<Partial<Record<VpiTabKey, VpiTabData>>>({});
  readonly tabLoading = signal<Partial<Record<VpiTabKey, boolean>>>({});

  /** Popup "Cập nhật" đang mở. */
  readonly popup = signal<VpiPopup | null>(null);

  readonly pickerVisible = signal(false);
  readonly pickerRows = signal<VpiEmployee[]>([]);
  readonly pickerLoading = signal(false);
  pickerKeyword = '';

  constructor(
    private readonly api: ViewPersonalInfoService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
    private readonly tabs: TabService,
    private readonly auth: AuthService,
    private readonly handoff: EmpHandoffService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
    // Bản gốc: mở trang không có PERSON_ID thì hiển thị chính user đăng nhập
    const personId = this.auth.currentUser()?.personId;
    if (personId) this.loadEmployee(personId, true);
  }

  // ==================== Tìm nhân viên ====================

  /** Enter / bấm kính lúp ở ô tìm kiếm: 1 kết quả thì chọn luôn, ngược lại mở modal chọn. */
  search(): void {
    const kw = this.keyword.trim();
    if (!kw) {
      this.openPicker('');
      return;
    }
    this.searching.set(true);
    this.api.searchEmployees(kw).subscribe({
      next: (rows) => {
        this.searching.set(false);
        const list = rows ?? [];
        if (list.length === 1) {
          this.selectEmployee(list[0]);
        } else {
          this.openPicker(kw, list);
        }
      },
      error: () => {
        this.searching.set(false);
        this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }

  openPicker(keyword: string, rows: VpiEmployee[] = []): void {
    this.pickerKeyword = keyword;
    this.pickerRows.set(rows);
    this.pickerVisible.set(true);
  }

  closePicker(): void {
    this.pickerVisible.set(false);
  }

  pickerSearch(): void {
    this.pickerLoading.set(true);
    this.api.searchEmployees(this.pickerKeyword.trim()).subscribe({
      next: (rows) => {
        this.pickerRows.set(rows ?? []);
        this.pickerLoading.set(false);
      },
      error: () => {
        this.pickerRows.set([]);
        this.pickerLoading.set(false);
        this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }

  selectEmployee(emp: Pick<VpiEmployee, 'personId' | 'empId'>): void {
    this.pickerVisible.set(false);
    this.keyword = emp.empId;
    this.loadEmployee(emp.personId);
  }

  /** Nút "Tìm kiếm" trên thanh công cụ - tải lại nhân viên đang xem (bản gốc navTabNum viewPersonalInfo?PERSON_ID=). */
  reload(): void {
    const personId = this.info()?.personId;
    if (personId) {
      this.loadEmployee(personId);
    } else {
      this.search();
    }
  }

  // ==================== Tải dữ liệu ====================

  /** @param silent true = không báo lỗi khi không tìm thấy (tự tải lúc mở trang, user có thể không có hồ sơ nhân viên) */
  private loadEmployee(personId: string, silent = false): void {
    this.requestedPersonId = personId;
    this.infoLoading.set(true);
    this.tabData.set({});
    this.tabLoading.set({});
    this.api.getInfo(personId).subscribe({
      next: (info) => {
        if (this.requestedPersonId !== personId) return; // đã chọn nhân viên khác
        this.info.set(info);
        this.keyword = info.empId;
        this.infoLoading.set(false);
        this.loadTab(this.currentTab(), true);
      },
      error: (err) => {
        if (this.requestedPersonId !== personId) return;
        this.info.set(null);
        this.infoLoading.set(false);
        if (silent && err?.status === 404) return;
        this.message.error(this.loadErrorText(err?.status));
      },
    });
  }

  private loadErrorText(status?: number): string {
    if (status === 404) return this.i18n.t('vpi.msg.empNotFound', 'Không tìm thấy nhân viên');
    if (status === 403) return this.i18n.t('edu.courseApply.msg.noPermission', 'Bạn không có quyền thực hiện chức năng này!');
    return this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!');
  }

  onTabChange(index: number): void {
    this.selectedTabIndex.set(index);
    this.loadTab(TAB_ORDER[index]);
  }

  /** Popup ngoại ngữ / hạng mục đặc biệt / bằng cấp vừa thay đổi dữ liệu. */
  reloadCurrentTab(): void {
    this.loadTab(this.currentTab(), true);
  }

  private currentTab(): VpiTabKey {
    return TAB_ORDER[this.selectedTabIndex()] ?? 'basic';
  }

  private loadTab(tab: VpiTabKey, force = false): void {
    const personId = this.info()?.personId;
    if (!personId || this.tabLoading()[tab] || (!force && this.tabData()[tab])) return;
    this.tabLoading.update((m) => ({ ...m, [tab]: true }));
    this.api.getTabData(personId, tab).subscribe({
      next: (data) => {
        // Bỏ qua kết quả về muộn của nhân viên trước nếu người dùng đã chọn nhân viên khác
        if (this.info()?.personId !== personId) return;
        this.tabData.update((m) => ({ ...m, [tab]: data ?? {} }));
        this.tabLoading.update((m) => ({ ...m, [tab]: false }));
      },
      error: () => {
        if (this.info()?.personId !== personId) return;
        this.tabData.update((m) => ({ ...m, [tab]: {} }));
        this.tabLoading.update((m) => ({ ...m, [tab]: false }));
        this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }

  data(tab: VpiTabKey): VpiTabData {
    return this.tabData()[tab] ?? {};
  }

  isTabLoading(tab: VpiTabKey): boolean {
    return !!this.tabLoading()[tab];
  }

  // ==================== Hiển thị ====================

  /** "x Năm y Tháng" (bản gốc ghép trong SQL, bản mới ghép theo ngôn ngữ đang dùng). */
  formatYearMonth(years: number | null, months: number | null): string {
    if (years == null && months == null) return '';
    return `${years ?? 0} ${this.i18n.t('common.year', 'Năm')} ${months ?? 0} ${this.i18n.t('common.month', 'Tháng')}`;
  }

  formatAge(years: number | null, months: number | null): string {
    if (years == null && months == null) return '';
    return `${years ?? 0} ${this.i18n.t('vpi.unit.age', 'Tuổi')} ${months ?? 0} ${this.i18n.t('common.month', 'Tháng')}`;
  }

  onPhotoError(event: Event): void {
    const img = event.target as HTMLImageElement;
    if (!img.src.endsWith(VPI_DEFAULT_PHOTO)) img.src = VPI_DEFAULT_PHOTO;
  }

  // ==================== Điều hướng ====================

  openEdit(key: VpiEditKey): void {
    const r = EDIT_ROUTES[key];
    this.sendEmployee(r.path);
    this.tabs.openTab(r.path, this.i18n.t(r.key, r.fb), 'route');
  }

  /** Chuyển nhân viên đang xem cho trang sắp mở (bản gốc truyền PERSON_ID trên URL). */
  private sendEmployee(path: string): void {
    const i = this.info();
    if (i) this.handoff.send(path, { personId: i.personId, empId: i.empId, localName: i.localName });
  }

  openPersonnelCard(): void {
    this.sendEmployee('/hr-card-info');
    this.tabs.openTab('/hr-card-info', this.i18n.t('vpi.btn.personnelCard', 'Thẻ nhân sự'), 'route');
  }
}
