import { CommonModule } from '@angular/common';
import { Component, OnInit, effect, input, model, signal } from '@angular/core';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzMessageService } from 'ng-zorro-antd/message';
import { I18nService } from '../../../i18n/i18n.service';
import { TranslatePipe } from '../../../i18n/translate.pipe';
import { AFFIRM_FLAG_LABELS, CPNY_HAE, RecAffirm } from '../recruit-common.model';
import { RecruitCommonService } from '../recruit-common.service';

import { TableQuickFilterDirective } from '../../../shared/table-quick-filter/table-quick-filter.directive';
/** Key dùng lại từ viewInterviewAffirmList.jsp bản gốc. */
const I18N_KEYS = [
  ...Object.values(AFFIRM_FLAG_LABELS).map((v) => v.key),
  'hr.hrm.empinfo.miashiqingkuang', 'hrm.recruit.level', 'alert.pa.pasalarycanshu.shehao',
  'alert.pa.pasalarycanshu.xingming', 'public.title.deptName', 'ess.trans.title.postGradeName',
  'is.joininstance.title.statement', 'hr.viewCompetence.title.MARK', 'hr.hrm.empinfo.Interview.opinion',
  'common.stt', 'common.noData', 'common.close', 'common.loadFail',
];

/**
 * Popup "Xem chi tiết" tình hình phỏng vấn - bản Angular của /hrm/recruit/viewInterviewAffirmList (Hanwha_HTSV):
 * danh sách người phỏng vấn theo cấp + trạng thái + điểm (HAE) + ý kiến.
 * Truyền recInterviewNo (resumeSearch / interviewProcess) hoặc recEmployeeNo (interviewScheduleConfirm).
 * Tiền tố id/class: "ral".
 */
@Component({
  selector: 'app-rec-affirm-list',
  standalone: true,
  imports: [TableQuickFilterDirective, CommonModule, NzModalModule, NzTableModule, NzTagModule, NzButtonModule, TranslatePipe],
  templateUrl: './rec-affirm-list.component.html',
})
export class RecAffirmListComponent implements OnInit {
  readonly visible = model(false);
  readonly recInterviewNo = input<string | null>(null);
  readonly recEmployeeNo = input<string | null>(null);
  readonly cpnyId = input<string>('');

  readonly loading = signal(false);
  readonly rows = signal<RecAffirm[]>([]);

  constructor(
    private readonly api: RecruitCommonService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
  ) {
    effect(() => {
      const interviewNo = this.recInterviewNo();
      const employeeNo = this.recEmployeeNo();
      if (this.visible() && (interviewNo || employeeNo)) {
        this.load(interviewNo, employeeNo);
      }
    });
  }

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
  }

  get isHae(): boolean {
    return this.cpnyId() === CPNY_HAE;
  }

  flagLabel(flag: string | null | undefined): { key: string; fallback: string; color: string } | null {
    return AFFIRM_FLAG_LABELS[flag ?? ''] ?? null;
  }

  close(): void {
    this.visible.set(false);
  }

  private load(recInterviewNo: string | null, recEmployeeNo: string | null): void {
    this.loading.set(true);
    this.rows.set([]);
    this.api.getAffirmList(recInterviewNo, recEmployeeNo).subscribe({
      next: (res) => {
        this.loading.set(false);
        if (!res.success) {
          this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
          return;
        }
        this.rows.set(res.data ?? []);
      },
      error: () => {
        this.loading.set(false);
        this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }
}
