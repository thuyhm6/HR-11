/** 1 dòng cấu hình SY_APP_CONFIG (xem SyAppConfigDto). */
export interface AppConfigRow {
  configKey: string;
  /** null = không ghi đè, dùng application.properties / biến môi trường (SECRET luôn null) */
  configValue: string | null;
  configGroup: string;
  valueType: AppConfigValueType;
  envName: string | null;
  description: string | null;
  useYn: string;
  sortNo: number | null;
  updateDate: string | null;
  updatedBy: string | null;
  defaultValue: string | null;
  effectiveValue: string | null;
  hotReload: boolean;
  pendingRestart: boolean;
  hasValue: boolean;
}

export type AppConfigValueType = 'TEXT' | 'NUMBER' | 'FLAG' | 'BOOLEAN' | 'LOG_LEVEL' | 'CRON' | 'SECRET';

export interface AppConfigSavePayload {
  configKey: string;
  configValue: string | null;
  configGroup: string;
  valueType: AppConfigValueType;
  envName: string | null;
  description: string | null;
  useYn: string;
  sortNo: number | null;
  newRecord: boolean;
  clearValue: boolean;
}

export interface AppConfigActionResult {
  success?: boolean;
  message?: string;
  error?: string;
  count?: number;
}

export const APP_CONFIG_GROUPS = ['SERVER', 'FILE', 'ATTENDANCE', 'CLEVERSE', 'LOGGING', 'MOBILE', 'OTHER'];

export const APP_CONFIG_VALUE_TYPES: AppConfigValueType[] = ['TEXT', 'NUMBER', 'FLAG', 'BOOLEAN', 'LOG_LEVEL', 'CRON', 'SECRET'];

export const APP_CONFIG_LOG_LEVELS = ['TRACE', 'DEBUG', 'INFO', 'WARN', 'ERROR', 'OFF'];
