import { CommonModule } from '@angular/common';
import { HttpErrorResponse } from '@angular/common/http';
import { Component, OnInit, WritableSignal, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzAlertModule } from 'ng-zorro-antd/alert';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzModalModule, NzModalService } from 'ng-zorro-antd/modal';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzTimelineModule } from 'ng-zorro-antd/timeline';

import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { Observable } from 'rxjs';
import { EssCheckResult, EssCheckStepStatus, EssCheckTable } from './view-ess-check-param-list.model';
import { ViewEssCheckParamListService } from './view-ess-check-param-list.service';

const I18N_KEYS = [
  'common.noData',
  'sys.essCheckParam.label.misDocId', 'sys.essCheckParam.placeholder.misDocId', 'sys.essCheckParam.btn.sync',
  'sys.essCheckParam.btn.copy', 'sys.essCheckParam.btn.forceApprove', 'sys.essCheckParam.msg.forceApproveTitle',
  'sys.essCheckParam.msg.forceApproveConfirm', 'sys.essCheckParam.msg.forceApproveFail', 'common.confirm', 'common.cancel', 'sys.essCheckParam.info', 'sys.essCheckParam.msg.required',
  'sys.essCheckParam.msg.copied', 'sys.essCheckParam.msg.copyFail', 'sys.essCheckParam.msg.syncFail', 'sys.essCheckParam.result.title',
  'sys.essCheckParam.result.applyNo', 'sys.essCheckParam.result.cleverseMisDocId', 'sys.essCheckParam.result.startedAt',
  'sys.essCheckParam.result.duration', 'sys.essCheckParam.step.errorDetail',
  'sys.essCheckParam.status.SUCCESS', 'sys.essCheckParam.status.WARNING', 'sys.essCheckParam.status.ERROR',
  'sys.essCheckParam.status.INFO', 'sys.essCheckParam.status.SKIPPED',
];

const STATUS_FALLBACK: Record<EssCheckStepStatus, string> = {
  SUCCESS: 'Thành công',
  WARNING: 'Cảnh báo',
  ERROR: 'Lỗi',
  INFO: 'Thông tin',
  SKIPPED: 'Bỏ qua',
};

const STATUS_TAG_COLOR: Record<EssCheckStepStatus, string> = {
  SUCCESS: 'success',
  WARNING: 'warning',
  ERROR: 'error',
  INFO: 'processing',
  SKIPPED: 'default',
};

const STATUS_DOT_COLOR: Record<EssCheckStepStatus, string> = {
  SUCCESS: 'green',
  WARNING: 'orange',
  ERROR: 'red',
  INFO: 'blue',
  SKIPPED: 'gray',
};

const STATUS_ALERT_TYPE: Record<EssCheckStepStatus, 'success' | 'info' | 'warning' | 'error'> = {
  SUCCESS: 'success',
  WARNING: 'warning',
  ERROR: 'error',
  INFO: 'info',
  SKIPPED: 'info',
};

/**
 * Kiểm tra đồng bộ phê duyệt Cleverse (menu /sys/essParam/viewEssCheckParamList).
 * Nhập MISDOCID -> backend chạy đủ quy trình đồng bộ như scheduler cho riêng văn bản đó và trả về nhật ký từng bước.
 */
@Component({
  selector: 'app-view-ess-check-param-list',
  standalone: true,
  imports: [
    CommonModule, FormsModule, NzCardModule, NzInputModule, NzButtonModule, NzAlertModule, NzTagModule,
    NzTimelineModule, NzTableModule, NzModalModule, TranslatePipe,
  ],
  templateUrl: './view-ess-check-param-list.component.html',
  styleUrl: './view-ess-check-param-list.component.css',
})
export class ViewEssCheckParamListComponent implements OnInit {
  misDocId = '';
  readonly syncing = signal(false);
  readonly approving = signal(false);
  readonly result = signal<EssCheckResult | null>(null);
  readonly errorMessage = signal<string | null>(null);

  constructor(
    private readonly api: ViewEssCheckParamListService,
    protected readonly i18n: I18nService,
    private readonly message: NzMessageService,
    private readonly modal: NzModalService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
  }

  sync(): void {
    const id = this.requireMisDocId();
    if (!id) return;
    this.run(this.api.sync(id), this.syncing, this.i18n.t('sys.essCheckParam.msg.syncFail', 'Đồng bộ thất bại!'));
  }

  /** Duyệt hết các cấp còn chờ trên VHR (khi Cleverse không đồng bộ về được) - hỏi xác nhận trước. */
  confirmForceApprove(): void {
    const id = this.requireMisDocId();
    if (!id) return;
    this.modal.confirm({
      nzTitle: this.i18n.t('sys.essCheckParam.msg.forceApproveTitle', 'Duyệt các cấp còn lại?'),
      nzContent: this.i18n.t('sys.essCheckParam.msg.forceApproveConfirm',
        'Tất cả các cấp đang chờ duyệt của đơn sẽ được DUYỆT trên VHR bằng tài khoản của bạn (chỉ xử lý trên VHR, không thay đổi gì trên Cleverse). Chỉ dùng khi kết quả duyệt trên Cleverse không đồng bộ về được. Tiếp tục?')
        + ` (MISDOCID: ${id})`,
      nzOkText: this.i18n.t('common.confirm', 'Xác nhận'),
      nzOkDanger: true,
      nzCancelText: this.i18n.t('common.cancel', 'Hủy'),
      nzOnOk: () => this.run(this.api.forceApprove(id), this.approving,
        this.i18n.t('sys.essCheckParam.msg.forceApproveFail', 'Duyệt các cấp còn lại thất bại!')),
    });
  }

  busy(): boolean {
    return this.syncing() || this.approving();
  }

  private requireMisDocId(): string | null {
    const id = this.misDocId.trim();
    if (!id) {
      this.message.warning(this.i18n.t('sys.essCheckParam.msg.required', 'Vui lòng nhập MISDOCID'));
      return null;
    }
    return this.busy() ? null : id;
  }

  private run(call: Observable<EssCheckResult>, loading: WritableSignal<boolean>, failText: string): void {
    loading.set(true);
    this.errorMessage.set(null);
    this.result.set(null);
    call.subscribe({
      next: (res) => {
        this.result.set(res);
        loading.set(false);
      },
      error: (err: HttpErrorResponse) => {
        this.errorMessage.set(err.error?.error || failText);
        loading.set(false);
      },
    });
  }

  statusLabel(status: EssCheckStepStatus): string {
    return this.i18n.t(`sys.essCheckParam.status.${status}`, STATUS_FALLBACK[status] ?? status);
  }

  tagColor(status: EssCheckStepStatus): string {
    return STATUS_TAG_COLOR[status] ?? 'default';
  }

  dotColor(status: EssCheckStepStatus): string {
    return STATUS_DOT_COLOR[status] ?? 'gray';
  }

  alertType(status: EssCheckStepStatus): 'success' | 'info' | 'warning' | 'error' {
    return STATUS_ALERT_TYPE[status] ?? 'info';
  }

  columnKeys(table: EssCheckTable): string[] {
    return Object.keys(table.columns ?? {});
  }

  cell(row: Record<string, unknown>, key: string): string {
    const v = row[key];
    return v === null || v === undefined ? '' : String(v);
  }

  /** Dòng chi tiết bắt đầu bằng ✘ / [LỖI] là lỗi, ⚠ là cảnh báo, ✔ là đạt. */
  detailClass(line: string): string {
    if (line.startsWith('✘') || line.startsWith('[LỖI]')) return 'vecpl-detail-error';
    if (line.startsWith('⚠')) return 'vecpl-detail-warning';
    if (line.startsWith('✔')) return 'vecpl-detail-ok';
    return '';
  }

  /** Sao chép toàn bộ nhật ký dạng text để gửi cho bộ phận kỹ thuật. */
  copyLog(): void {
    const res = this.result();
    if (!res) return;
    const lines: string[] = [
      `MISDOCID: ${res.inputMisDocId} | Cleverse: ${res.cleverseMisDocId ?? ''} | APPLY_NO: ${res.applyNo ?? ''}`,
      `${res.startedAt} | ${res.durationMs} ms | ${res.overallStatus}: ${res.summary}`,
      '',
    ];
    for (const step of res.steps) {
      lines.push(`${step.no}. [${step.status}] ${step.title} (${step.durationMs} ms)`);
      lines.push(`   ${step.message ?? ''}`);
      for (const d of step.details ?? []) lines.push(`   - ${d}`);
      for (const t of step.tables ?? []) {
        const keys = this.columnKeys(t);
        lines.push(`   [${t.title}]`);
        lines.push('   ' + keys.map((k) => t.columns[k]).join(' | '));
        for (const r of t.rows ?? []) lines.push('   ' + keys.map((k) => this.cell(r, k)).join(' | '));
      }
      if (step.errorDetail) lines.push(`   ${step.errorDetail.replace(/\n/g, '\n   ')}`);
      lines.push('');
    }
    navigator.clipboard?.writeText(lines.join('\n')).then(
      () => this.message.success(this.i18n.t('sys.essCheckParam.msg.copied', 'Đã sao chép nhật ký đồng bộ')),
      () => this.message.error(this.i18n.t('sys.essCheckParam.msg.copyFail', 'Không sao chép được nhật ký')),
    );
  }
}
