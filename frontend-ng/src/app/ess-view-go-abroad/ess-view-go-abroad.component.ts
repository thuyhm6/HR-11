import { CommonModule } from '@angular/common';
import { Component, ElementRef, OnInit, ViewChild, computed, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzSpinModule } from 'ng-zorro-antd/spin';
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { NzMessageService } from 'ng-zorro-antd/message';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { EssViewGoAbroadService } from './ess-view-go-abroad.service';
import { EssGoAbroadDto, EssGoAbroadRegisterDto } from './ess-view-go-abroad.model';

/** Key dùng trong trang - nội dung văn bản thông báo (song ngữ Anh - Việt cố định như bản gốc) đặt ở
 *  namespace ess.goAbroad.doc.* để có thể sửa câu chữ trong messages*.properties mà không cần build lại. */
const I18N_KEYS = [
  'ess.viewMonthDetailConfirmList.QUEDINGYAO.a',
  'common.search', 'common.print', 'common.noData', 'common.loadFail',
  'ess.goAbroad.doc.address1', 'ess.goAbroad.doc.address2', 'ess.goAbroad.doc.date',
  'ess.goAbroad.doc.titleVi', 'ess.goAbroad.doc.titleEn',
  'ess.goAbroad.doc.basis1En', 'ess.goAbroad.doc.basis1Vi',
  'ess.goAbroad.doc.basis2En', 'ess.goAbroad.doc.basis2Vi',
  'ess.goAbroad.doc.announce', 'ess.goAbroad.doc.article1', 'ess.goAbroad.doc.article1En',
  'ess.goAbroad.doc.article1Vi', 'ess.goAbroad.doc.fullName', 'ess.goAbroad.doc.empId',
  'ess.goAbroad.doc.position', 'ess.goAbroad.doc.dept', 'ess.goAbroad.doc.newSalaryEn',
  'ess.goAbroad.doc.newSalaryVi', 'ess.goAbroad.doc.basicSalary', 'ess.goAbroad.doc.positionAllowance',
  'ess.goAbroad.doc.article2', 'ess.goAbroad.doc.appliedEn', 'ess.goAbroad.doc.appliedVi',
  'ess.goAbroad.doc.contractEn', 'ess.goAbroad.doc.contractVi',
];

const EN_MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/**
 * Bản Angular của ess/empinfo/essViewGoAbroad.jsp (Hanwha_HTSV) - tên gốc là "GoAbroad" nhưng nội dung
 * thực tế là THÔNG BÁO TĂNG LƯƠNG của nhân viên đang đăng nhập: chọn đợt "Quyết định"
 * (HR_RECRUIT_REGISTER_INFO type 80000058) → hiển thị văn bản thông báo với lương cơ bản + phụ cấp vị
 * trí mới (HR_EMPLOYEE_Y). Ngày hiệu lực luôn là 01/03 của năm đợt quyết định (bản gốc: 2026 nếu
 * REGISTER_DATE chứa "2026", ngược lại 2025 - ở đây tổng quát hóa theo năm của REGISTER_DATE).
 * Thông tin Họ tên / Mã NV / Vị trí / Phòng lấy từ HR_EMPLOYEE (bản gốc lấy từ LoginUser trong session).
 */
@Component({
  selector: 'app-ess-view-go-abroad',
  standalone: true,
  imports: [CommonModule, FormsModule, NzButtonModule, NzSelectModule, NzSpinModule, NzEmptyModule, TranslatePipe],
  templateUrl: './ess-view-go-abroad.component.html',
  styleUrl: './ess-view-go-abroad.component.css',
})
export class EssViewGoAbroadComponent implements OnInit {
  @ViewChild('printArea') printAreaEl?: ElementRef<HTMLDivElement>;

  readonly registers = signal<EssGoAbroadRegisterDto[]>([]);
  readonly detail = signal<EssGoAbroadDto | null>(null);
  readonly loading = signal(false);
  readonly loaded = signal(false);

  selectedSeq: string | null = null;
  /** Đợt đang hiển thị (theo lần bấm Tìm kiếm gần nhất) - dùng để tính năm hiệu lực. */
  private readonly shownSeq = signal<string | null>(null);

  /** Năm hiệu lực = năm của REGISTER_DATE đợt đang hiển thị; không đọc được thì 2025 như bản gốc. */
  readonly effectiveYear = computed(() => {
    const reg = this.registers().find((r) => r.seq === this.shownSeq());
    const m = reg?.registerDate?.match(/(19|20)\d{2}/);
    return m ? m[0] : '2025';
  });
  readonly effectiveDateVi = computed(() => `01/03/${this.effectiveYear()}`);
  readonly effectiveMonthEn = EN_MONTHS[2];

  constructor(
    private readonly api: EssViewGoAbroadService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
    this.loadRegisters();
  }

  private loadRegisters(): void {
    this.loading.set(true);
    this.api.getRegisterList().subscribe({
      next: (list) => {
        this.registers.set(list ?? []);
        // Giống bản gốc: mặc định chọn đợt mới nhất (BE đã sắp xếp SEQ giảm dần) và hiển thị luôn
        this.selectedSeq = this.registers()[0]?.seq ?? null;
        if (this.selectedSeq) {
          this.search();
        } else {
          this.loading.set(false);
          this.loaded.set(true);
        }
      },
      error: () => {
        this.loading.set(false);
        this.loaded.set(true);
        this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }

  search(): void {
    this.loading.set(true);
    const seq = this.selectedSeq;
    this.api.getDetail(seq).subscribe({
      next: (res) => {
        this.detail.set(res?.data ?? null);
        this.shownSeq.set(res?.data?.registerSeq ?? seq);
        this.loading.set(false);
        this.loaded.set(true);
      },
      error: () => {
        this.detail.set(null);
        this.loading.set(false);
        this.loaded.set(true);
        this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }

  /** In văn bản thông báo - mở cửa sổ mới chỉ chứa vùng văn bản (giống cách pa-month-person-info). */
  print(): void {
    const html = this.printAreaEl?.nativeElement.innerHTML;
    if (!html) return;
    const printWin = window.open('', '_blank');
    if (!printWin) return;
    const base = `${window.location.origin}/`;
    printWin.document.write(
      `<!DOCTYPE html><html><head><meta charset="UTF-8"><base href="${base}"><style>${EVGA_PRINT_CSS}</style></head>` +
        `<body><div class="evga-doc">${html}</div></body></html>`,
    );
    printWin.document.close();
    printWin.onload = () => {
      printWin.focus();
      printWin.print();
      printWin.close();
    };
  }
}

/** CSS cho cửa sổ in (component CSS bị encapsulate nên không dùng được ở cửa sổ mới). */
const EVGA_PRINT_CSS = [
  '@page { size: A4; margin: 15mm; }',
  'body { font-family: "Times New Roman", Times, serif; color: #000; margin: 0; }',
  '.evga-doc { max-width: 800px; margin: 0 auto; }',
  '.evga-doc p, .evga-doc li, .evga-doc td { font-size: 14px; line-height: 2; margin: 0; }',
  '.evga-doc table { width: 100%; border-collapse: collapse; }',
  '.evga-head-logo img { width: 100%; }',
  '.evga-head-addr { text-align: center; font-weight: bold; }',
  '.evga-dashed { border: 0; border-top: 2px dashed #000; margin: 20px 0; }',
  '.evga-date { text-align: right; font-weight: bold; }',
  '.evga-title { text-align: center; margin: 20px 0; }',
  '.evga-title h1 { font-size: 2rem; font-weight: bold; margin: 0; line-height: 1.4; }',
  '.evga-announce { text-align: center; font-size: 1.5rem; font-weight: bold; margin: 20px 0 0; line-height: 2; }',
  '.evga-i { font-style: italic; }',
  '.evga-b { font-weight: bold; }',
  '.evga-mt { margin-top: 15px !important; }',
  '.evga-colon { margin-right: 15px; }',
].join('\n');
