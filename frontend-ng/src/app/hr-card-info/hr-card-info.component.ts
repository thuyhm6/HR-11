import { CommonModule, formatDate } from '@angular/common';
import { Component, DestroyRef, ElementRef, OnInit, ViewChild, inject, signal } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { FormsModule } from '@angular/forms';
import { forkJoin } from 'rxjs';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzTreeSelectModule } from 'ng-zorro-antd/tree-select';
import { NzTreeNodeOptions } from 'ng-zorro-antd/tree';
import { NzAlertModule } from 'ng-zorro-antd/alert';
import { NzCheckboxModule } from 'ng-zorro-antd/checkbox';
import { NzModalModule, NzModalService } from 'ng-zorro-antd/modal';
import { NzSpinModule } from 'ng-zorro-antd/spin';
import { NzMessageService } from 'ng-zorro-antd/message';
import { I18nService } from '../i18n/i18n.service';
import { EmpHandoffService } from '../shared/emp-handoff.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { resolveEmpPhotoUrl } from '../manage-emp-position-info/emp-position-detail-modal.component';
import {
  AuthDeptNode,
  CodeItem,
  HrCardDto,
  HrCardEmployeeDto,
  HrCardEvaluationDto,
  HrCardSearchCriteria,
} from './hr-card-info.model';
import { HrCardInfoService } from './hr-card-info.service';
import { EmpKeywordInputComponent } from '../shared/emp-keyword-input/emp-keyword-input.component';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
/** Các key message.properties dùng trong trang này - tải trước 1 lần ở ngOnInit (xem I18nService). */
const I18N_KEYS = [
  'hrm.empinfo.nameAndEmpid', 'vdp.search.empKeyword.placeholder', 'hrm.recruitManage.DATE_STARTED',
  'hrm.empinfo.LEAVE_DATE', 'essDept.dept', 'vdp.search.dept.placeholder', 'hrm.empinfo.Department_include',
  'ess.infoApply.renzhizhuangtai', 'hrm.empinfo.EMP_TYPE_CODE_NAME', 'common.selectAll',
  'essDept.search', 'essDept.clearFilter', 'common.stt', 'common.empId', 'common.empName', 'common.deptName',
  'common.duty', 'common.dateJoined', 'common.totalRows', 'common.loadFail', 'common.close', 'common.print',
  'common.confirm', 'mep.msg.loadDeptFailed',
  'hcv.action.printCard', 'hcv.modal.previewTitle', 'hcv.msg.loadCardFailed',
  'hcv.msg.confirmPrintAll', 'hcv.msg.tooMany', 'hcv.msg.noEmployee',
  'hcv.card.department', 'hcv.card.contractStart', 'hcv.card.regPlace', 'hcv.card.rank', 'hcv.card.contractEnd',
  'hcv.card.political', 'hcv.card.mainBusiness', 'hcv.card.finalEdu', 'hcv.card.birthday', 'hcv.card.costCenter',
  'hcv.card.gradSchool', 'hcv.card.gender', 'hcv.card.stateService', 'hcv.card.major', 'hcv.card.homePhone',
  'hcv.card.divisionEntry', 'hcv.card.gradDate', 'hcv.card.tel', 'hcv.card.dateEntry', 'hcv.card.national',
  'hcv.card.married', 'hcv.card.personEmail', 'hcv.card.cEmail', 'hcv.card.marryDate', 'hcv.card.presentAdd',
  'hcv.card.eagleMId',
  'hcv.section.education', 'hcv.section.family', 'hcv.section.experience', 'hcv.section.mainBusiness',
  'hcv.section.qualification', 'hcv.section.training', 'hcv.section.evaluation', 'hcv.section.order',
  'hcv.col.admissions', 'hcv.col.graduation', 'hcv.col.education', 'hcv.col.institutionName', 'hcv.col.relation',
  'hcv.col.name', 'hcv.col.startDate', 'hcv.col.endDate', 'hcv.col.companyName', 'hcv.col.remarks',
  'hcv.col.qualification', 'hcv.col.grade', 'hcv.col.issuing', 'hcv.col.evidence', 'hcv.col.effective',
  'hcv.col.trainingCourse', 'hcv.col.fraction', 'hcv.col.ability', 'hcv.col.orderDate', 'hcv.col.orderDistinguish',
  'essDept.year', 'common.position', 'common.empType',
];

/** Tình trạng làm việc mặc định = Đang làm việc (bản gốc EMP_OFFICE = '15119'). */
const DEFAULT_EMP_OFFICE = '15119';
/** Code cha của Chức cấp (bản gốc HTSV: PARENT_CODE_NO in '14015813','14015815'). */
const GRADE_PARENT_CODES = ['14015813', '14015815'];
/** Giới hạn số thẻ mỗi lần in - khớp HrCardInfoServiceImpl.MAX_CARDS. */
const MAX_CARDS = 300;
const DEFAULT_PHOTO = '/assets/images/users/dummy-avatar.jpg';

/** Số dòng cố định của từng bảng trên thẻ (bản gốc độn dòng trống bằng UNION ALL ở SQL). */
export const HCV_ROWS = {
  education: 6,
  family: 6,
  experience: 3,
  mainBusiness: 5,
  qualification: 5,
  training: 4,
  evaluation: 4,
  order: 5,
} as const;

/**
 * Thẻ nhân sự - bản Angular của hrm/empinfo/viewHTSVCardInfoList.jsp (dự án HTSV). Giữ nguyên bộ điều kiện
 * tìm kiếm (mã/tên, ngày vào làm, ngày nghỉ việc, phòng ban + phòng ban cấp dưới, tình trạng làm việc,
 * chức cấp, loại nhân viên) và nguyên layout thẻ (HR CARD khổ A4 dọc, mỗi nhân viên 1 trang).
 * Khác bản gốc: kết quả tìm kiếm hiển thị dạng nz-table để chọn nhân viên cần in; "In thẻ" khi không
 * chọn ai sẽ in toàn bộ danh sách (giống bản gốc in toàn bộ kết quả).
 */
@Component({
  selector: 'app-hr-card-info',
  standalone: true,
  imports: [TableQuickFilterDirective, EmpKeywordInputComponent, 
    CommonModule,
    FormsModule,
    NzTableModule,
    NzCardModule,
    NzInputModule,
    NzSelectModule,
    NzButtonModule,
    NzDatePickerModule,
    NzTreeSelectModule,
    NzAlertModule,
    NzCheckboxModule,
    NzModalModule,
    NzSpinModule,
    TranslatePipe,
  ],
  templateUrl: './hr-card-info.component.html',
  styleUrl: './hr-card-info.component.css',
})
export class HrCardInfoComponent implements OnInit {
  @ViewChild('hcvPrintArea') printAreaEl?: ElementRef<HTMLDivElement>;

  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;
  readonly rowCounts = HCV_ROWS;
  readonly months = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];
  readonly logoUrl = '/assets/images/HR_Card_logo.jpg';

  readonly rows = signal<HrCardEmployeeDto[]>([]);
  readonly loading = signal(false);
  readonly searched = signal(false);
  readonly errorMessage = signal<string | null>(null);
  readonly deptTreeErrorMessage = signal<string | null>(null);

  readonly deptNodes = signal<NzTreeNodeOptions[]>([]);
  readonly gradeOptions = signal<CodeItem[]>([]);
  readonly empTypeOptions = signal<CodeItem[]>([]);
  readonly empOfficeOptions = signal<CodeItem[]>([]);

  readonly checkedIds = signal<Set<string>>(new Set());
  readonly cardVisible = signal(false);
  readonly cardLoading = signal(false);
  readonly cards = signal<HrCardDto[]>([]);

  keyword = '';
  joinRange: Date[] = [];
  leaveRange: Date[] = [];
  deptNo: string | null = null;
  sonFlag = false;
  empOffices: string[] = [DEFAULT_EMP_OFFICE];
  gradeNos: string[] = [];
  empTypeCodes: string[] = [];

  private readonly destroyRef = inject(DestroyRef);
  private readonly handoff = inject(EmpHandoffService);

  constructor(
    private readonly api: HrCardInfoService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
    private readonly modal: NzModalService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
    this.joinRange = this.defaultJoinRange();
    this.loadDeptTree();
    this.loadCodeOptions();
    // Mở từ nút "Cập nhật" / "Thẻ nhân sự" của trang Tổng hợp thông tin nhân viên -> tìm sẵn nhân viên đó
    this.handoff.receive('/hr-card-info').pipe(takeUntilDestroyed(this.destroyRef)).subscribe((emp) => {
      this.clearSearch();
      this.joinRange = []; // bỏ bộ lọc mặc định (ngày vào, trạng thái) để luôn thấy đúng nhân viên
      this.empOffices = [];
      this.keyword = emp.empId;
      this.search();
    });
  }

  // ===================== Tìm kiếm =====================

  search(): void {
    this.loading.set(true);
    this.errorMessage.set(null);
    this.checkedIds.set(new Set());
    this.api.searchEmployees(this.buildCriteria()).subscribe({
      next: (rows) => {
        this.rows.set(rows ?? []);
        this.loading.set(false);
        this.searched.set(true);
      },
      error: (err) => {
        this.errorMessage.set(err?.error?.error || this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
        this.rows.set([]);
        this.loading.set(false);
      },
    });
  }

  clearSearch(): void {
    this.keyword = '';
    this.joinRange = this.defaultJoinRange();
    this.leaveRange = [];
    this.deptNo = null;
    this.sonFlag = false;
    this.empOffices = [DEFAULT_EMP_OFFICE];
    this.gradeNos = [];
    this.empTypeCodes = [];
    this.rows.set([]);
    this.checkedIds.set(new Set());
    this.searched.set(false);
    this.errorMessage.set(null);
  }

  // ===================== Chọn dòng =====================

  isChecked(personId: string): boolean {
    return this.checkedIds().has(personId);
  }

  toggleChecked(personId: string, checked: boolean): void {
    const next = new Set(this.checkedIds());
    if (checked) next.add(personId);
    else next.delete(personId);
    this.checkedIds.set(next);
  }

  /** "Chọn tất cả" áp dụng cho toàn bộ kết quả tìm kiếm (không chỉ trang hiện tại). */
  isAllChecked(): boolean {
    const rows = this.rows();
    return rows.length > 0 && rows.every((r) => this.checkedIds().has(r.personId));
  }

  isIndeterminate(): boolean {
    const size = this.checkedIds().size;
    return size > 0 && !this.isAllChecked();
  }

  toggleAll(checked: boolean): void {
    this.checkedIds.set(checked ? new Set(this.rows().map((r) => r.personId)) : new Set());
  }

  // ===================== Xem trước / In thẻ =====================

  openCardForEmp(personId: string): void {
    this.openCardModal([personId]);
  }

  /** In thẻ: các nhân viên đã chọn; không chọn ai thì hỏi để in toàn bộ danh sách (giống bản gốc). */
  printCard(): void {
    const selected = this.rows().filter((r) => this.checkedIds().has(r.personId)).map((r) => r.personId);
    if (selected.length > 0) {
      this.openCardModal(selected);
      return;
    }
    const all = this.rows().map((r) => r.personId);
    if (all.length === 0) {
      this.message.warning(this.i18n.t('hcv.msg.noEmployee', 'Không có nhân viên nào để in thẻ.'));
      return;
    }
    this.modal.confirm({
      nzTitle: this.i18n.t('common.confirm', 'Xác nhận'),
      nzContent: this.i18n
        .t('hcv.msg.confirmPrintAll', 'Chưa chọn nhân viên nào. In thẻ cho toàn bộ {0} nhân viên trong danh sách?')
        .replace('{0}', String(all.length)),
      nzOnOk: () => this.openCardModal(all),
    });
  }

  closeCardModal(): void {
    this.cardVisible.set(false);
    this.cards.set([]);
  }

  /** In - ghi HTML đã render của vùng xem trước vào iframe ẩn rồi gọi print(); mỗi thẻ 1 trang A4. */
  executePrint(): void {
    const html = this.printAreaEl?.nativeElement.innerHTML;
    if (!html) return;
    const iframe = document.createElement('iframe');
    iframe.style.cssText = 'position:fixed;right:0;bottom:0;width:0;height:0;border:0;visibility:hidden;';
    document.body.appendChild(iframe);
    const win = iframe.contentWindow;
    const doc = win?.document;
    if (!win || !doc) {
      iframe.remove();
      return;
    }
    doc.open();
    doc.write(
      `<!DOCTYPE html><html><head><meta charset="UTF-8"><base href="${document.baseURI}">` +
        `<style>${HCV_PRINT_BASE_CSS}\n${this.collectCardCss()}</style></head><body>${html}</body></html>`,
    );
    doc.close();
    const cleanup = () => setTimeout(() => iframe.remove(), 500);
    win.onafterprint = cleanup;
    // Chờ ảnh (logo, ảnh nhân viên) tải xong rồi mới in - tối đa 5 giây.
    const images = Array.from(doc.images);
    const loaded = images.map(
      (img) =>
        new Promise<void>((resolve) => {
          if (img.complete) resolve();
          else {
            img.onload = () => resolve();
            img.onerror = () => resolve();
          }
        }),
    );
    const timeout = new Promise<void>((resolve) => setTimeout(resolve, 5000));
    Promise.race([Promise.all(loaded), timeout]).then(() => {
      win.focus();
      win.print();
    });
  }

  // ===================== Helper cho template =====================

  photoUrl(photoPath: string | null | undefined): string {
    return resolveEmpPhotoUrl(photoPath) ?? DEFAULT_PHOTO;
  }

  onPhotoError(event: Event): void {
    const img = event.target as HTMLImageElement;
    if (!img.src.endsWith(DEFAULT_PHOTO)) img.src = DEFAULT_PHOTO;
  }

  /** Độn dòng trống cho đủ số dòng cố định của bảng (bản gốc độn ở SQL). */
  pad<T>(list: T[] | null | undefined, size: number): (T | null)[] {
    const result: (T | null)[] = list ? list.slice(0, size) : [];
    while (result.length < size) result.push(null);
    return result;
  }

  evMonth(ev: HrCardEvaluationDto | null, month: number): string {
    if (!ev) return '';
    return (ev[`month${month}` as keyof HrCardEvaluationDto] as string | null) ?? '';
  }

  // ===================== Private =====================

  private openCardModal(personIds: string[]): void {
    if (personIds.length > MAX_CARDS) {
      this.message.warning(
        this.i18n.t('hcv.msg.tooMany', 'Chỉ in tối đa {0} thẻ mỗi lần.').replace('{0}', String(MAX_CARDS)),
      );
      return;
    }
    this.cards.set([]);
    this.cardLoading.set(true);
    this.cardVisible.set(true);
    this.api.getCards(personIds).subscribe({
      next: (cards) => {
        this.cards.set(cards ?? []);
        this.cardLoading.set(false);
      },
      error: (err) => {
        this.cardLoading.set(false);
        this.cardVisible.set(false);
        this.message.error(err?.error?.error || this.i18n.t('hcv.msg.loadCardFailed', 'Lỗi tải dữ liệu thẻ nhân sự'));
      },
    });
  }

  private buildCriteria(): HrCardSearchCriteria {
    return {
      keyword: this.keyword.trim(),
      startDateJoin: this.fmt(this.joinRange?.[0]),
      endDateJoin: this.fmt(this.joinRange?.[1]),
      startDateLeft: this.fmt(this.leaveRange?.[0]),
      endDateLeft: this.fmt(this.leaveRange?.[1]),
      deptNo: this.deptNo ?? '',
      sonFlag: this.sonFlag,
      empOffices: this.empOffices ?? [],
      gradeNos: this.gradeNos ?? [],
      empTypeCodes: this.empTypeCodes ?? [],
    };
  }

  /** Bản gốc: ngày vào làm mặc định từ 3 tháng trước đến hôm nay. */
  private defaultJoinRange(): Date[] {
    const to = new Date();
    const from = new Date(to);
    from.setMonth(from.getMonth() - 3);
    return [from, to];
  }

  private fmt(d: Date | null | undefined): string {
    return d ? formatDate(d, 'dd/MM/yyyy', 'en-US') : '';
  }

  /** Lấy các rule CSS của thẻ (class "hcvc-...") từ stylesheet của trang - Angular đã gắn attribute
   *  _ngcontent vào selector và innerHTML copy sang iframe vẫn giữ attribute đó nên rule vẫn khớp.
   *  Nhờ vậy CSS thẻ chỉ khai báo 1 nơi (hr-card-info.component.css) cho cả màn hình lẫn bản in. */
  private collectCardCss(): string {
    const out: string[] = [];
    for (const sheet of Array.from(document.styleSheets)) {
      let rules: CSSRuleList;
      try {
        rules = sheet.cssRules;
      } catch {
        continue; // stylesheet khác origin - bỏ qua
      }
      for (const rule of Array.from(rules)) {
        if (rule.cssText.includes('hcvc-')) out.push(rule.cssText);
      }
    }
    return out.join('\n');
  }

  private loadDeptTree(): void {
    this.api.getAuthorizedDepartments().subscribe({
      next: (list) => this.deptNodes.set(this.buildDeptTree(list ?? [])),
      error: () =>
        this.deptTreeErrorMessage.set(this.i18n.t('mep.msg.loadDeptFailed', 'Lỗi khi tải danh sách phòng ban')),
    });
  }

  private buildDeptTree(list: AuthDeptNode[]): NzTreeNodeOptions[] {
    const map = new Map<string, NzTreeNodeOptions & { parent: string }>();
    list.forEach((d) => map.set(d.id, { title: d.text, key: d.id, parent: d.parent, children: [] }));
    const roots: NzTreeNodeOptions[] = [];
    map.forEach((node) => {
      if (node.parent && node.parent !== '0' && map.has(node.parent)) map.get(node.parent)!.children!.push(node);
      else roots.push(node);
    });
    const markLeaf = (nodes: NzTreeNodeOptions[]) =>
      nodes.forEach((n) => {
        n.isLeaf = !n.children?.length;
        if (n.children?.length) markLeaf(n.children);
      });
    markLeaf(roots);
    return roots;
  }

  private loadCodeOptions(): void {
    this.api.getCodeList('15118').subscribe((list) => this.empOfficeOptions.set(list ?? []));
    this.api.getCodeList('13864').subscribe((list) => this.empTypeOptions.set(list ?? []));
    forkJoin(GRADE_PARENT_CODES.map((code) => this.api.getCodeList(code))).subscribe((lists) =>
      this.gradeOptions.set(lists.flatMap((l) => l ?? [])),
    );
  }
}

/** CSS nền cho iframe in (khổ giấy + reset) - CSS của thẻ lấy từ component qua collectCardCss(). */
const HCV_PRINT_BASE_CSS = [
  '@page { size: A4 portrait; margin: 8mm; }',
  '* { box-sizing: border-box; -webkit-print-color-adjust: exact; print-color-adjust: exact; }',
  'html, body { margin: 0; padding: 0; background: #fff; }',
].join('\n');
