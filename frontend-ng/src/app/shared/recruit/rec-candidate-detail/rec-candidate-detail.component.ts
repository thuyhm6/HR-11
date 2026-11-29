import { CommonModule } from '@angular/common';
import { Component, OnInit, effect, input, model, signal } from '@angular/core';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzDescriptionsModule } from 'ng-zorro-antd/descriptions';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzSpinModule } from 'ng-zorro-antd/spin';
import { NzMessageService } from 'ng-zorro-antd/message';
import { I18nService } from '../../../i18n/i18n.service';
import { TranslatePipe } from '../../../i18n/translate.pipe';
import { CPNY_HAE, RecEmployee } from '../recruit-common.model';
import { RecruitCommonService } from '../recruit-common.service';

/** Key dùng lại từ addSingleRecPageHub.jsp / singleRecPageHubInfo.jsp bản gốc (đã có đủ 5 file properties). */
const I18N_KEYS = [
  'hrm.recruit.candidateInfo', 'hrm.recruit.downloadCv', 'hrm.recruit.msg.cvNotFound',
  'alert.pa.pasalarycanshu.xingming', 'hr.viewCondSql.title.ZHENGJIANLEIXING', 'hrm.addRecPage.IdCardNo.k',
  'empsubject.officePhone', 'hrm.empinfo.FAM_ADDRESS', 'empsubject.sexName', 'hr.viewCondSql.title.GUOJI',
  'main.home.message.chushengriqi', 'hrm.empinfo.MARITAL_STATUS_NAME', 'hr.viewPersonalInfo.title.FINAL_SCHOOL',
  'hr.viewPersonalInfo.title.FINAL_DEGREE_NAME', 'hr.viewPersonalInfo.title.SUBJECTNAME',
  'hr.viewPersonalInfo.title.END_DATE', 'ess.personalinfo.title.email', 'hrm.addRecPage.postDivision.k',
  'hrm.addRecPage.workExperience.k', 'rp.report.title.year', 'hrm.empinfo.ORG_NAME_LOCAL',
  'hrm.viewpassportFamily.SHENFENZHENGHAOMA.b', 'hr.viewDisabled.title.DISABLED_AFFIRM_DATE',
  'hr.viewCredential.title.CREDENTIAL_SOURCE', 'hrm.empinfo.ORIGIN.Z', 'hrm.recruitManage.BIYECHENGJI.Z',
  'hrm.recruitManage.PINGJUNFENSHU.Z', 'hrm.empinfo.Foreign_language_ability', 'hr.viewWorkInfo.title.CPNY_NAME',
  'hrm.addRecPage.interviewPeriod.k', 'pa.ins.alert.message.exportdata.fileAdd', 'hrm.empinfo.UPDATED_BY',
  'hrm.empinfo.UPDATE_DATE', 'common.close', 'common.loadFail',
];

/**
 * Popup xem thông tin ứng viên (chỉ đọc) - bản Angular của singleRecPageHubInfo.jsp (HTSV) /
 * addSingleRecPageHub.jsp mở dạng dialog (HAE) ở dự án Hanwha_HTSV. Dùng chung ở resumeSelection, resumeSearch,
 * interviewSchedule, interviewScheduleConfirm, interviewProcess. Tiền tố id/class: "rcd".
 */
@Component({
  selector: 'app-rec-candidate-detail',
  standalone: true,
  imports: [CommonModule, NzModalModule, NzDescriptionsModule, NzButtonModule, NzSpinModule, TranslatePipe],
  templateUrl: './rec-candidate-detail.component.html',
  styleUrl: './rec-candidate-detail.component.css',
})
export class RecCandidateDetailComponent implements OnInit {
  readonly visible = model(false);
  readonly recEmployeeNo = input<string | null>(null);
  readonly cpnyId = input<string>('');

  readonly loading = signal(false);
  readonly data = signal<RecEmployee | null>(null);

  constructor(
    private readonly api: RecruitCommonService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
  ) {
    effect(() => {
      const no = this.recEmployeeNo();
      if (this.visible() && no) {
        this.load(no);
      }
    });
  }

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
  }

  /** Mẫu HAE chỉ dùng cho công ty HAE; các công ty khác hiển thị theo mẫu HTSV. */
  get isHtsv(): boolean {
    return this.cpnyId() !== CPNY_HAE;
  }

  /** Người/ngày thay đổi: chưa sửa lần nào thì hiện người/ngày tạo (giống JSP gốc). */
  get changer(): string {
    const d = this.data();
    if (!d) return '';
    return d.updatedBy ? `${d.updatedName ?? ''} (${d.updatedBy})` : d.createdBy ? `${d.createdName ?? ''} (${d.createdBy})` : '';
  }

  get changeDate(): string {
    const d = this.data();
    return (d?.updatedBy ? d.updateDate : d?.createDate) ?? '';
  }

  close(): void {
    this.visible.set(false);
  }

  downloadCv(): void {
    const d = this.data();
    if (!d?.recEmployeeNo) return;
    this.api.downloadCv(d.recEmployeeNo, d.fileName).subscribe((ok) => {
      if (!ok) this.message.warning(this.i18n.t('hrm.recruit.msg.cvNotFound', 'Không tìm thấy file CV!'));
    });
  }

  private load(no: string): void {
    this.loading.set(true);
    this.data.set(null);
    this.api.getDetail(no).subscribe({
      next: (res) => {
        this.loading.set(false);
        if (!res.success) {
          this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
          return;
        }
        this.data.set(res.data ?? null);
      },
      error: () => {
        this.loading.set(false);
        this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }
}
