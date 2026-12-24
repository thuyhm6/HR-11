import { CommonModule, formatDate } from '@angular/common';
import { Component, OnInit, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzMessageService } from 'ng-zorro-antd/message';
import * as XLSX from 'xlsx';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { CodeItem } from '../hrm-info-search/hrm-info-search.model';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import {
  AFFIRM_FLAG, CPNY_HAE, REC_COMMON_I18N_KEYS, REC_TYPE, REC_TYPE_LABELS,
} from '../shared/recruit/recruit-common.model';
import { RecruitCommonService } from '../shared/recruit/recruit-common.service';
import { RecCandidateDetailComponent } from '../shared/recruit/rec-candidate-detail/rec-candidate-detail.component';
import { RecAffirmListComponent } from '../shared/recruit/rec-affirm-list/rec-affirm-list.component';
import { RecEmployee, RecSearchCriteria } from './resume-search.model';
import { ResumeSearchService } from './resume-search.service';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
const I18N_KEYS = [
  ...REC_COMMON_I18N_KEYS,
  'hr.viewWorkInfo.title.CPNY_NAME', 'sys.affirm.title.euqal', 'sys.affirm.title.moreThanEqualTo',
  'org.title.status', 'is.joininstance.title.statement', 'ess.viewApply.title.pass', 'ess.viewApply.title.reject',
  'hrm.addRecPage.interviewPeriod.k', 'hrm.resumeSearch.weimianshi.k',
];

/**
 * Bản Angular của /hrm/recruit/resumeSearch (resumeSearch.jsp, Hanwha_HTSV) - Tra cứu hồ sơ ứng viên theo
 * trạng thái hồ sơ, tình hình phỏng vấn, kinh nghiệm, đợt tuyển dụng... Bấm họ tên để xem thông tin ứng viên,
 * bấm "Xem" ở cột Tình hình phỏng vấn để xem ý kiến từng người phỏng vấn (viewInterviewAffirmList).
 * Tiền tố id/class: "rss".
 */
@Component({
  selector: 'app-resume-search',
  standalone: true,
  imports: [TableQuickFilterDirective, 
    CommonModule, FormsModule, NzTableModule, NzCardModule, NzInputModule, NzSelectModule, NzButtonModule,
    NzDatePickerModule, NzTagModule, TranslatePipe, RecCandidateDetailComponent, RecAffirmListComponent,
  ],
  templateUrl: './resume-search.component.html',
  styleUrl: './resume-search.component.css',
})
export class ResumeSearchComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;
  readonly REC_TYPE = REC_TYPE;
  readonly AFFIRM_FLAG = AFFIRM_FLAG;
  readonly cpnyId = signal('');

  // ── Tìm kiếm ──
  searchKeyword = '';
  searchPostType: string | null = null;
  searchOldCompany = '';
  searchTelphone = '';
  searchFinalEdu: string | null = null;
  searchEqOrMore = '0';
  searchWorkExperience = '';
  /** Lần đầu mở trang gốc không gửi điều kiện trạng thái → mặc định "Tất cả". */
  searchRecType: string | null = null;
  searchFinalConfirm: string | null = null;
  searchPeriod: Date | null = null;

  readonly postTypeOptions = signal<CodeItem[]>([]);
  readonly finalEduOptions = signal<CodeItem[]>([]);

  readonly rows = signal<RecEmployee[]>([]);
  readonly loading = signal(false);
  pageIndex = 1;
  pageSize = 50;

  detailVisible = false;
  detailNo: string | null = null;
  affirmVisible = false;
  affirmInterviewNo: string | null = null;

  constructor(
    private readonly api: ResumeSearchService,
    private readonly common: RecruitCommonService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
    this.common.getCpnyId().subscribe((c) => this.cpnyId.set(c));
    this.common.getCodes('postType').subscribe((l) => this.postTypeOptions.set(l));
    this.common.getCodes('finalEdu').subscribe((l) => this.finalEduOptions.set(l));
  }

  get isHae(): boolean {
    return this.cpnyId() === CPNY_HAE;
  }

  private t(key: string, fallback: string): string {
    return this.i18n.t(key, fallback);
  }

  recTypeLabel(recType: string | null | undefined): { key: string; fallback: string; color: string } | null {
    return REC_TYPE_LABELS[recType ?? ''] ?? null;
  }

  search(): void {
    const hae = this.isHae;
    const criteria: RecSearchCriteria = {
      keyword: this.searchKeyword.trim(),
      postTypeCode: hae ? null : this.searchPostType,
      oldCompany: hae ? this.searchOldCompany.trim() : '',
      empTelphone: hae ? this.searchTelphone.trim() : '',
      finalEduCode: this.searchFinalEdu,
      eqOrMore: this.searchEqOrMore,
      workExperience: this.searchWorkExperience.trim(),
      recType: this.searchRecType,
      finalConfirm: this.searchFinalConfirm,
      interviewPeriod: this.searchPeriod ? formatDate(this.searchPeriod, 'dd/MM/yyyy', 'en-US') : '',
    };
    this.loading.set(true);
    this.api.getList(criteria).subscribe({
      next: (res) => {
        this.loading.set(false);
        if (!res.success) {
          this.message.error(this.common.errorText(res, 'common.loadFail', 'Tải dữ liệu thất bại!'));
          return;
        }
        this.rows.set(res.data ?? []);
        this.pageIndex = 1;
      },
      error: () => {
        this.loading.set(false);
        this.message.error(this.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }

  openDetail(row: RecEmployee): void {
    this.detailNo = row.recEmployeeNo ?? null;
    this.detailVisible = true;
  }

  /** Chưa có lịch phỏng vấn (REC_INTERVIEW_NO rỗng) → báo "Chưa phỏng vấn" như JSP gốc. */
  openAffirm(row: RecEmployee): void {
    if (!row.recInterviewNo) {
      this.message.warning(this.t('hrm.resumeSearch.weimianshi.k', 'Chưa phỏng vấn'));
      return;
    }
    this.affirmInterviewNo = row.recInterviewNo;
    this.affirmVisible = true;
  }

  exportExcel(): void {
    const hae = this.isHae;
    const status = (r: RecEmployee) => {
      const l = this.recTypeLabel(r.recType);
      return l ? this.t(l.key, l.fallback) : '';
    };
    const cols: { label: string; value: (r: RecEmployee) => string | null | undefined; wch: number }[] = [
      { label: this.t('alert.pa.pasalarycanshu.xingming', 'Họ tên'), value: (r) => r.empName, wch: 22 },
      { label: this.t('hr.viewPersonalInfo.title.FINAL_DEGREE_NAME', 'Trình độ học vấn'), value: (r) => r.finalEduName, wch: 16 },
      hae
        ? { label: this.t('hr.viewPersonalInfo.title.FINAL_SCHOOL', 'Trường tốt nghiệp'), value: (r: RecEmployee) => r.finalSchool, wch: 22 }
        : { label: this.t('hrm.addRecPage.postDivision.k', 'Vị trí công việc'), value: (r: RecEmployee) => r.postTypeName, wch: 18 },
      { label: this.t('empsubject.sexName', 'Giới tính'), value: (r) => r.sexName, wch: 10 },
      { label: this.t('hrm.empinfo.AGE', 'Độ tuổi'), value: (r) => r.age, wch: 8 },
      { label: this.t('hr.viewCondSql.title.GUOJI', 'Quốc tịch'), value: (r) => r.nationalityName, wch: 12 },
      ...(hae ? [] : [{ label: this.t('empsubject.officePhone', 'Điện thoại'), value: (r: RecEmployee) => r.empTelphone, wch: 14 }]),
      { label: this.t('hr.viewRelation.title.FAM_ADDRESS', 'Địa chỉ'), value: (r) => r.empAddress, wch: 30 },
      { label: this.t('is.joininstance.title.statement', 'Trạng thái'), value: status, wch: 16 },
      ...(hae ? [
        { label: this.t('hrm.addRecPage.workExperience.k', 'Kinh nghiệm'), value: (r: RecEmployee) => r.workExperience, wch: 10 },
        { label: this.t('hr.viewWorkInfo.title.CPNY_NAME', 'Đơn vị làm việc'), value: (r: RecEmployee) => r.oldCompany, wch: 20 },
        { label: this.t('hrm.addRecPage.interviewPeriod.k', 'Đợt tuyển dụng'), value: (r: RecEmployee) => r.interviewPeriod, wch: 14 },
      ] : []),
    ];
    const header = [this.t('common.stt', 'STT'), ...cols.map((c) => c.label)];
    const body = this.rows().map((r, i) => [i + 1, ...cols.map((c) => c.value(r) ?? '')]);
    const sheet = XLSX.utils.aoa_to_sheet([header, ...body]);
    sheet['!cols'] = [{ wch: 6 }, ...cols.map((c) => ({ wch: c.wch }))];
    const book = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(book, sheet, 'ResumeSearch');
    XLSX.writeFile(book, `tra_cuu_ho_so_${formatDate(new Date(), 'yyyyMMdd', 'en-US')}.xlsx`);
  }
}
