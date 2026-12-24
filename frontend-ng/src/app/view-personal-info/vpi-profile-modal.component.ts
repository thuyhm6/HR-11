import { CommonModule } from '@angular/common';
import { Component, EventEmitter, Input, OnInit, Output, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzCheckboxModule } from 'ng-zorro-antd/checkbox';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzModalModule, NzModalService } from 'ng-zorro-antd/modal';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzSpinModule } from 'ng-zorro-antd/spin';
import { Observable } from 'rxjs';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { fromIsoDate, toIsoDate } from '../shared/iso-date.util';
import { VpiInfo } from './view-personal-info.model';
import { ViewPersonalInfoService } from './view-personal-info.service';
import { VPI_CODE, VpiCode, VpiProfileEdit } from './vpi-edit.model';

type TextKey = 'idcardNo' | 'issuingAuthority' | 'origin' | 'religion' | 'cellphone' | 'homePhone' | 'officePhone'
  | 'singId' | 'regPlace' | 'emailSecond' | 'email';
type CodeKey = 'cvUpdateStatus' | 'sexcode' | 'nationalityCode' | 'nationCode' | 'maritalStatusCode'
  | 'politicalOutlook' | 'existSingle' | 'residentialDistinction';

interface ProfileField {
  key: TextKey | CodeKey | 'dob' | 'weddingDate' | 'idcardStartDate';
  kind: 'text' | 'code' | 'date';
  i18n: string;
  fb: string;
  max?: number;
  parentCode?: string;
}

/** Các ô của form Thông tin cá nhân - thứ tự giống trang gốc viewHrPersonalInfo (nhánh HTSV). max = độ dài cột DB. */
const PROFILE_FIELDS: ProfileField[] = [
  { key: 'idcardNo', kind: 'text', i18n: 'epi.field.idcardNo', fb: 'CMND', max: 200 },
  { key: 'idcardStartDate', kind: 'date', i18n: 'epi.field.idcardDate', fb: 'Ngày cấp' },
  { key: 'issuingAuthority', kind: 'text', i18n: 'epi.field.issuingAuthority', fb: 'Nơi cấp', max: 80 },
  { key: 'cvUpdateStatus', kind: 'code', i18n: 'epi.field.cvUpdateStatus', fb: 'CV update status', parentCode: VPI_CODE.cvUpdateStatus },
  { key: 'dob', kind: 'date', i18n: 'epi.field.dob', fb: 'Ngày sinh' },
  { key: 'origin', kind: 'text', i18n: 'epi.field.birthPlace', fb: 'Nơi sinh', max: 200 },
  { key: 'sexcode', kind: 'code', i18n: 'epi.field.gender', fb: 'Giới tính', parentCode: VPI_CODE.gender },
  { key: 'nationalityCode', kind: 'code', i18n: 'epi.field.nationality', fb: 'Quốc tịch', parentCode: VPI_CODE.nationality },
  { key: 'nationCode', kind: 'code', i18n: 'epi.field.ethnicity', fb: 'Dân tộc', parentCode: VPI_CODE.nation },
  { key: 'religion', kind: 'text', i18n: 'epi.field.religion', fb: 'Tôn giáo', max: 50 },
  { key: 'cellphone', kind: 'text', i18n: 'epi.field.phone', fb: 'Điện thoại', max: 200 },
  { key: 'maritalStatusCode', kind: 'code', i18n: 'epi.field.maritalStatus', fb: 'Tình trạng hôn nhân', parentCode: VPI_CODE.marital },
  { key: 'weddingDate', kind: 'date', i18n: 'epi.field.weddingDate', fb: 'Ngày kết hôn' },
  { key: 'politicalOutlook', kind: 'code', i18n: 'epi.field.politicalStatus', fb: 'Tình trạng chính trị', parentCode: VPI_CODE.political },
  { key: 'existSingle', kind: 'code', i18n: 'epi.field.existSingle', fb: 'EagleM', parentCode: VPI_CODE.existSingle },
  { key: 'singId', kind: 'text', i18n: 'vpi.field.singId', fb: 'EagleM ID', max: 30 },
  { key: 'homePhone', kind: 'text', i18n: 'epi.field.homePhone', fb: 'ĐT gia đình', max: 200 },
  { key: 'officePhone', kind: 'text', i18n: 'epi.field.companyPhone', fb: 'ĐT công ty', max: 200 },
  { key: 'residentialDistinction', kind: 'code', i18n: 'epi.field.residence', fb: 'Chỗ ở', parentCode: VPI_CODE.residence },
  { key: 'regPlace', kind: 'text', i18n: 'epi.field.houseTp', fb: 'Hộ khẩu', max: 200 },
  { key: 'emailSecond', kind: 'text', i18n: 'epi.field.email', fb: 'Email', max: 100 },
  { key: 'email', kind: 'text', i18n: 'epi.field.companyEmail', fb: 'Email công ty', max: 100 },
];

/**
 * Popup cập nhật "Thông tin cơ bản" (viewEmpInfo - chỉ sửa được ngày kết thúc thử việc) và "Thông tin cá nhân"
 * (viewHrPersonalInfo) của dự án HTSV.
 */
@Component({
  selector: 'app-vpi-profile-modal',
  standalone: true,
  imports: [
    CommonModule, FormsModule, NzButtonModule, NzCheckboxModule, NzDatePickerModule, NzInputModule, NzModalModule,
    NzSelectModule, NzSpinModule, TranslatePipe,
  ],
  templateUrl: './vpi-profile-modal.component.html',
})
export class VpiProfileModalComponent implements OnInit {
  @Input({ required: true }) mode!: 'basicInfo' | 'profile';
  @Input({ required: true }) info!: VpiInfo;
  /** Lưu thành công - trang cha tải lại thông tin nhân viên. */
  @Output() saved = new EventEmitter<void>();
  /** Popup đã đóng hẳn (sau hiệu ứng) - trang cha gỡ component. */
  @Output() closed = new EventEmitter<void>();

  readonly fields = PROFILE_FIELDS;
  readonly visible = signal(true);
  readonly loading = signal(true);
  readonly saving = signal(false);
  readonly codes = signal<Record<string, VpiCode[]>>({});
  readonly updatedText = signal('');

  endProbationDate: Date | null = null;
  profile: VpiProfileEdit | null = null;
  dates: Record<string, Date | null> = {};
  /** Ngày cấp CMND lưu dạng chữ: dữ liệu cũ có thể sai định dạng, chỉ ghi lại khi người dùng thật sự sửa. */
  idcardDateChanged = false;

  constructor(
    private readonly api: ViewPersonalInfoService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
    private readonly modal: NzModalService,
  ) {}

  ngOnInit(): void {
    const personId = this.info.personId;
    if (this.mode === 'basicInfo') {
      this.api.getBasic(personId).subscribe({
        next: (b) => {
          this.endProbationDate = fromIsoDate(b.endProbationDate);
          this.setUpdated(b);
        },
        error: () => this.loadFailed(),
      });
      return;
    }
    PROFILE_FIELDS.filter((f) => f.parentCode).forEach((f) =>
      this.api.getCodes(f.parentCode!).subscribe({
        next: (list) => this.codes.update((m) => ({ ...m, [f.key]: list ?? [] })),
        error: () => this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!')),
      }),
    );
    this.api.getProfile(personId).subscribe({
      next: (p) => {
        this.profile = p;
        this.dates = {
          dob: fromIsoDate(p.dob),
          weddingDate: fromIsoDate(p.weddingDate),
          idcardStartDate: this.parseDmy(p.idcardStartDate),
        };
        this.setUpdated(p);
      },
      error: () => this.loadFailed(),
    });
  }

  onDateChange(key: string): void {
    if (key === 'idcardStartDate') this.idcardDateChanged = true;
  }

  setYn(key: 'armyOrNot' | 'obstacleOrNot', checked: boolean): void {
    this.profile![key] = checked ? 'Y' : 'N';
  }

  save(): void {
    if (this.loading()) return;
    if (this.mode === 'profile' && !this.profile?.localName?.trim()) {
      this.message.error(`${this.i18n.t('epi.field.fullName', 'Họ tên')}: ${this.i18n.t('common.required', 'Bắt buộc nhập')}`);
      return;
    }
    this.modal.confirm({
      nzTitle: this.i18n.t('hrm.empinfo.SAVE_CONFIRM', 'Đồng ý lưu không?'),
      nzOkText: this.i18n.t('common.save', 'Lưu'),
      nzCancelText: this.i18n.t('common.cancel', 'Hủy'),
      nzOnOk: () => this.doSave(),
    });
  }

  private doSave(): void {
    this.saving.set(true);
    this.buildRequest().subscribe({
      next: () => {
        this.saving.set(false);
        this.message.success(this.i18n.t('common.saveSuccess', 'Lưu thành công!'));
        this.saved.emit();
        this.visible.set(false);
      },
      error: () => {
        this.saving.set(false);
        this.message.error(this.i18n.t('common.saveFail', 'Lưu thất bại!'));
      },
    });
  }

  private buildRequest(): Observable<unknown> {
    if (this.mode === 'basicInfo') {
      return this.api.saveBasic({ personId: this.info.personId, endProbationDate: toIsoDate(this.endProbationDate) });
    }
    const p = this.profile!;
    return this.api.saveProfile({
      ...p,
      personId: this.info.personId,
      localName: p.localName!.trim(),
      dob: toIsoDate(this.dates['dob']),
      weddingDate: toIsoDate(this.dates['weddingDate']),
      idcardStartDate: this.idcardDateChanged ? this.toDmy(this.dates['idcardStartDate']) : p.idcardStartDate,
    });
  }

  private setUpdated(u: { updatedByName?: string | null; updatedIp?: string | null; updateDate?: string | null }): void {
    this.updatedText.set([u.updatedByName, u.updatedIp, u.updateDate].filter((v) => !!v).join(' / '));
    this.loading.set(false);
  }

  private loadFailed(): void {
    this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
    this.visible.set(false);
  }

  private parseDmy(s: string | null): Date | null {
    const m = /^(\d{1,2})[/.-](\d{1,2})[/.-](\d{4})$/.exec((s ?? '').trim());
    return m ? new Date(+m[3], +m[2] - 1, +m[1]) : null;
  }

  private toDmy(d: Date | null): string | null {
    return toIsoDate(d)?.split('-').reverse().join('/') ?? null;
  }
}
