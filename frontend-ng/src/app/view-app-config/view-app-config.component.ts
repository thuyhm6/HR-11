import { CommonModule } from '@angular/common';
import { HttpErrorResponse } from '@angular/common/http';
import { Component, OnInit, computed, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzAlertModule } from 'ng-zorro-antd/alert';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzCheckboxModule } from 'ng-zorro-antd/checkbox';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzInputNumberModule } from 'ng-zorro-antd/input-number';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzSwitchModule } from 'ng-zorro-antd/switch';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzTagModule } from 'ng-zorro-antd/tag';

import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import {
  APP_CONFIG_GROUPS,
  APP_CONFIG_LOG_LEVELS,
  APP_CONFIG_VALUE_TYPES,
  AppConfigRow,
  AppConfigValueType,
} from './view-app-config.model';
import { ViewAppConfigService } from './view-app-config.service';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
const I18N_KEYS = [
  'common.stt', 'common.action', 'common.status', 'common.active', 'common.inactive',
  'common.search', 'common.clearFilter', 'common.addNew', 'common.save', 'common.close',
  'common.delete', 'common.edit', 'common.confirm', 'common.cancel', 'common.noData', 'common.totalRows',
  'common.loadFail', 'common.saveSuccess', 'common.saveFail', 'common.deleteSuccess', 'common.deleteFail',
  'sys.appConfig.search.keyword', 'sys.appConfig.search.keyword.placeholder', 'sys.appConfig.search.group',
  'sys.appConfig.btn.reload', 'sys.appConfig.info',
  'sys.appConfig.col.group', 'sys.appConfig.col.key', 'sys.appConfig.col.description', 'sys.appConfig.col.dbValue',
  'sys.appConfig.col.defaultValue', 'sys.appConfig.col.effectiveValue', 'sys.appConfig.col.apply',
  'sys.appConfig.tag.hot', 'sys.appConfig.tag.restart', 'sys.appConfig.tag.pending', 'sys.appConfig.tag.useDefault',
  'sys.appConfig.label.key', 'sys.appConfig.label.group', 'sys.appConfig.label.type', 'sys.appConfig.label.value',
  'sys.appConfig.label.envName', 'sys.appConfig.label.description', 'sys.appConfig.label.sortNo',
  'sys.appConfig.label.useYn', 'sys.appConfig.label.defaultHint', 'sys.appConfig.label.valuePlaceholder',
  'sys.appConfig.label.secretPlaceholder', 'sys.appConfig.label.clearSecret',
  'sys.appConfig.msg.addTitle', 'sys.appConfig.msg.editTitle', 'sys.appConfig.msg.confirmDelete',
  'sys.appConfig.msg.keyRequired', 'sys.appConfig.msg.reloadSuccess', 'sys.appConfig.msg.savedHot',
  'sys.appConfig.msg.savedRestart', 'sys.appConfig.flag.on', 'sys.appConfig.flag.off',
];

interface AppConfigForm {
  configKey: string;
  configValue: string | null;
  configGroup: string;
  valueType: AppConfigValueType;
  envName: string;
  description: string;
  sortNo: number | null;
  useYn: boolean;
  clearValue: boolean;
  hasValue: boolean;
  defaultValue: string | null;
}

const EMPTY_FORM: AppConfigForm = {
  configKey: '', configValue: null, configGroup: 'OTHER', valueType: 'TEXT', envName: '', description: '',
  sortNo: 0, useYn: true, clearValue: false, hasValue: false, defaultValue: null,
};

/**
 * Cấu hình hệ thống (SY_APP_CONFIG): đưa các biến môi trường / application.properties lên giao diện.
 * Giá trị DB đè lên file cấu hình và biến môi trường khi khởi động (DbAppConfigEnvironmentPostProcessor);
 * key hỗ trợ cập nhật nóng (logging.level.*, các cờ bật/tắt) có hiệu lực ngay sau khi lưu.
 */
@Component({
  selector: 'app-view-app-config',
  standalone: true,
  imports: [TableQuickFilterDirective, 
    CommonModule, FormsModule, NzTableModule, NzCardModule, NzInputModule, NzInputNumberModule, NzSelectModule,
    NzSwitchModule, NzCheckboxModule, NzButtonModule, NzModalModule, NzAlertModule, NzTagModule, TranslatePipe,
  ],
  templateUrl: './view-app-config.component.html',
  styleUrl: './view-app-config.component.css',
})
export class ViewAppConfigComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;
  readonly groups = APP_CONFIG_GROUPS;
  readonly valueTypes = APP_CONFIG_VALUE_TYPES;
  readonly logLevels = APP_CONFIG_LOG_LEVELS;

  readonly rows = signal<AppConfigRow[]>([]);
  readonly loading = signal(false);
  readonly reloading = signal(false);
  readonly errorMessage = signal<string | null>(null);
  readonly pendingCount = computed(() => this.rows().filter((r) => r.pendingRestart).length);

  searchKeyword = '';
  searchGroup: string | null = null;

  readonly modalVisible = signal(false);
  readonly saving = signal(false);
  readonly isNew = signal(true);
  readonly modalTitle = computed(() =>
    this.isNew()
      ? this.i18n.t('sys.appConfig.msg.addTitle', 'Thêm cấu hình')
      : this.i18n.t('sys.appConfig.msg.editTitle', 'Cập nhật cấu hình'),
  );
  form: AppConfigForm = { ...EMPTY_FORM };

  readonly deleteVisible = signal(false);
  readonly deleting = signal(false);
  deleteTargetKey = '';

  constructor(
    private readonly api: ViewAppConfigService,
    protected readonly i18n: I18nService,
    private readonly message: NzMessageService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
  }

  search(): void {
    this.loading.set(true);
    this.errorMessage.set(null);
    this.api.list(this.searchKeyword.trim(), this.searchGroup).subscribe({
      next: (rows) => {
        this.rows.set(rows ?? []);
        this.loading.set(false);
      },
      error: (err: HttpErrorResponse) => {
        this.errorMessage.set(err.error?.error || this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
        this.rows.set([]);
        this.loading.set(false);
      },
    });
  }

  clearSearch(): void {
    this.searchKeyword = '';
    this.searchGroup = null;
    this.search();
  }

  reload(): void {
    this.reloading.set(true);
    this.api.reload().subscribe({
      next: (res) => {
        this.reloading.set(false);
        this.message.success(this.i18n.t('sys.appConfig.msg.reloadSuccess', 'Đã tải lại cấu hình từ DB') + ` (${res.count ?? 0})`);
        this.search();
      },
      error: (err: HttpErrorResponse) => {
        this.reloading.set(false);
        this.message.error(err.error?.error || this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }

  // ==================== Thêm / Sửa ====================

  openAddModal(): void {
    this.isNew.set(true);
    this.form = { ...EMPTY_FORM, configGroup: this.searchGroup || 'OTHER' };
    this.modalVisible.set(true);
  }

  openEditModal(row: AppConfigRow): void {
    this.isNew.set(false);
    this.form = {
      configKey: row.configKey,
      configValue: row.configValue,
      configGroup: row.configGroup,
      valueType: row.valueType,
      envName: row.envName ?? '',
      description: row.description ?? '',
      sortNo: row.sortNo,
      useYn: row.useYn !== 'N',
      clearValue: false,
      hasValue: row.hasValue,
      defaultValue: row.defaultValue,
    };
    this.modalVisible.set(true);
  }

  closeModal(): void {
    this.modalVisible.set(false);
  }

  /** Đổi kiểu thì bỏ giá trị cũ không còn hợp lệ với ô nhập mới. */
  onTypeChange(): void {
    this.form.configValue = null;
  }

  saveForm(): void {
    const key = this.form.configKey.trim();
    if (!key) {
      this.message.warning(this.i18n.t('sys.appConfig.msg.keyRequired', 'Vui lòng nhập Key cấu hình!'));
      return;
    }
    const value = this.form.configValue == null ? null : String(this.form.configValue).trim() || null;
    this.saving.set(true);
    this.api
      .save({
        configKey: key,
        configValue: value,
        configGroup: this.form.configGroup,
        valueType: this.form.valueType,
        envName: this.form.envName.trim() || null,
        description: this.form.description.trim() || null,
        useYn: this.form.useYn ? 'Y' : 'N',
        sortNo: this.form.sortNo,
        newRecord: this.isNew(),
        clearValue: this.form.clearValue,
      })
      .subscribe({
        next: () => {
          this.saving.set(false);
          this.modalVisible.set(false);
          this.message.success(
            this.isHotKey(key)
              ? this.i18n.t('sys.appConfig.msg.savedHot', 'Đã lưu và áp dụng ngay.')
              : this.i18n.t('sys.appConfig.msg.savedRestart', 'Đã lưu. Cần khởi động lại ứng dụng để có hiệu lực.'),
          );
          this.search();
        },
        error: (err: HttpErrorResponse) => {
          this.saving.set(false);
          this.message.error(err.error?.error || this.i18n.t('common.saveFail', 'Lưu thất bại!'));
        },
      });
  }

  // ==================== Xóa ====================

  openDeleteConfirm(row: AppConfigRow): void {
    this.deleteTargetKey = row.configKey;
    this.deleteVisible.set(true);
  }

  closeDeleteConfirm(): void {
    this.deleteVisible.set(false);
  }

  confirmDelete(): void {
    this.deleting.set(true);
    this.api.delete(this.deleteTargetKey).subscribe({
      next: () => {
        this.deleting.set(false);
        this.deleteVisible.set(false);
        this.message.success(this.i18n.t('common.deleteSuccess', 'Xóa thành công!'));
        this.search();
      },
      error: (err: HttpErrorResponse) => {
        this.deleting.set(false);
        this.message.error(err.error?.error || this.i18n.t('common.deleteFail', 'Xóa thất bại!'));
      },
    });
  }

  /** Khớp AppConfigRules.isHotReload ở backend - chỉ dùng để chọn câu thông báo. */
  private isHotKey(key: string): boolean {
    const row = this.rows().find((r) => r.configKey === key);
    return row ? row.hotReload : key.startsWith('logging.level.');
  }
}
