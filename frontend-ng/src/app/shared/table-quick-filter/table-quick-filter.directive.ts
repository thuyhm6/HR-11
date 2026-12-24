import {
  ChangeDetectionStrategy, Component, ComponentRef, Directive, ElementRef, Input, OnChanges, OnDestroy, OnInit,
  SimpleChanges, ViewContainerRef, inject, signal,
} from '@angular/core';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzTableComponent, NzTableDataService } from 'ng-zorro-antd/table';
import { I18nService } from '../../i18n/i18n.service';
import { TranslatePipe } from '../../i18n/translate.pipe';

/**
 * Ô "Lọc nhanh" chèn phía trên bảng (giống vvel-quick-filter của view-vac-emp-list).
 * Dùng (input) thay vì ngModel để không bị bắt buộc thuộc tính name khi bảng nằm trong <form>.
 */
@Component({
  selector: 'app-table-quick-filter-box',
  standalone: true,
  imports: [NzInputModule, TranslatePipe],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    @if (visible()) {
      <div class="tqf-wrap">
        <input nz-input type="search" class="tqf-input" autocomplete="off" [value]="keyword()"
               (input)="onInput($any($event.target).value)"
               [placeholder]="'common.quickFilter' | translate:'Lọc nhanh'">
      </div>
    }
  `,
  styles: [`
    :host { display: block; }
    .tqf-wrap { display: flex; justify-content: flex-end; margin-bottom: .5rem; }
    .tqf-input { max-width: 260px; }
  `],
})
export class TableQuickFilterBoxComponent {
  readonly keyword = signal('');
  readonly visible = signal(false);
  onChange: (kw: string) => void = () => {};

  onInput(value: string): void {
    this.keyword.set(value ?? '');
    this.onChange(this.keyword());
  }
}

/** Bỏ dấu tiếng Việt + chữ thường để so khớp không phân biệt dấu. */
function normalize(s: string): string {
  return s.normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/g, 'd').replace(/Đ/g, 'D').toLowerCase();
}

const ISO_DATE = /^(\d{4})-(\d{2})-(\d{2})(?:[T ](\d{2}:\d{2}))?/;

/** Gom text của 1 dòng: giá trị primitive cấp 1 (+ dạng DD/MM/YYYY cho chuỗi ngày ISO). */
function rowText(row: unknown): string {
  if (row == null) return '';
  if (typeof row !== 'object') return normalize(String(row));
  const parts: string[] = [];
  for (const v of Object.values(row as Record<string, unknown>)) {
    if (v == null || typeof v === 'object' || typeof v === 'function') continue;
    const s = String(v);
    parts.push(s);
    const m = typeof v === 'string' ? ISO_DATE.exec(s) : null;
    if (m) parts.push(`${m[3]}/${m[2]}/${m[1]}` + (m[4] ? ` ${m[4]}` : ''));
  }
  return normalize(parts.join('\u0001'));
}

/**
 * Lọc nhanh client-side cho MỌI nz-table của component có import directive này.
 * - Tự chèn ô "Lọc nhanh" ngay phía trên bảng, lọc trên toàn bộ nzData (phân trang client)
 *   hoặc trên trang hiện tại (bảng phân trang server - nzFrontPagination=false).
 * - Template phải duyệt dòng qua biến tham chiếu bảng: `@for (row of tbl.data; ...)`.
 * - Tắt cho 1 bảng: thêm thuộc tính `noQuickFilter` vào thẻ nz-table.
 */
@Directive({
  selector: 'nz-table:not([noQuickFilter])',
  standalone: true,
})
export class TableQuickFilterDirective implements OnInit, OnChanges, OnDestroy {
  /** Nhận cùng binding [nzData] với NzTableComponent (ngOnChanges chạy sau component). */
  @Input() nzData: readonly any[] | null | undefined = [];

  private readonly table = inject(NzTableComponent);
  private readonly dataService = inject(NzTableDataService);
  private readonly host = inject(ElementRef<HTMLElement>);
  private readonly vcr = inject(ViewContainerRef);
  private readonly i18n = inject(I18nService);

  private box?: ComponentRef<TableQuickFilterBoxComponent>;
  private keyword = '';
  private source: readonly any[] = [];
  private textCache = new WeakMap<object, string>();

  ngOnInit(): void {
    void this.i18n.loadKeys(['common.quickFilter']);
    this.box = this.vcr.createComponent(TableQuickFilterBoxComponent);
    this.box.instance.onChange = (kw) => {
      this.keyword = normalize(kw.trim());
      if (this.table.nzFrontPagination) this.dataService.updatePageIndex(1);
      this.apply();
    };
    // createComponent chèn SAU host -> chuyển node lên TRƯỚC bảng.
    const hostEl = this.host.nativeElement as HTMLElement;
    hostEl.parentNode?.insertBefore(this.box.location.nativeElement, hostEl);
    this.apply();
  }

  ngOnChanges(changes: SimpleChanges): void {
    if (changes['nzData']) {
      this.source = this.nzData ?? [];
      this.textCache = new WeakMap();
      if (this.box) this.apply();
    }
  }

  ngOnDestroy(): void {
    this.box?.destroy();
  }

  private apply(): void {
    const kw = this.keyword;
    const data = kw ? this.source.filter((r) => this.text(r).includes(kw)) : this.source;
    if (kw || data !== this.table.nzData) {
      this.table.nzData = data;
      this.dataService.updateListOfData(data as any[]);
    }
    this.box?.instance.visible.set(this.source.length > 0 || !!kw);
  }

  private text(row: any): string {
    if (row == null || typeof row !== 'object') return rowText(row);
    let t = this.textCache.get(row);
    if (t === undefined) {
      t = rowText(row);
      this.textCache.set(row, t);
    }
    return t;
  }
}
