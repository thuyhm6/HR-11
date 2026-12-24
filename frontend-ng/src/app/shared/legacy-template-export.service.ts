import { Injectable } from '@angular/core';
import { NzMessageService } from 'ng-zorro-antd/message';
import { Observable, map } from 'rxjs';

import { I18nService } from '../i18n/i18n.service';
import { ViewRetrieveSqlMasterListService } from '../view-retrieve-sql-master-list/view-retrieve-sql-master-list.service';

/** Key i18n mà màn hình dùng nút "Xuất theo mẫu" cần nạp (gộp vào I18N_KEYS của component). */
export const LEGACY_TEMPLATE_EXPORT_I18N_KEYS = ['common.exportTemplate', 'common.exportFail', 'common.noData'];

/**
 * Xuất Excel theo file mẫu gốc dự án Hanwha_HTSV (templates/report/<SQL_SEQ>.xlsx) cho màn hình - thay nút Excel bản
 * gốc gửi form seach_* tới /disc/autoExcel/exportLOtImportExcel?SQL_SEQMEAN=xxx.
 *
 * Gọi chung API chạy báo cáo AutoExcel (/disc/autoExcel/api/export); bộ lọc truyền đúng tên field mà màn hình dùng
 * cho API list - backend (ScreenListReportDataProvider) chạy lại query của màn hình rồi điền vào file mẫu.
 */
@Injectable({ providedIn: 'root' })
export class LegacyTemplateExportService {
  constructor(
    private readonly autoExcel: ViewRetrieveSqlMasterListService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
  ) {}

  /** Tải file; báo lỗi/không có dữ liệu bằng NzMessage. Phát true nếu đã tải được file. */
  export(sqlSeq: string, filter: Record<string, string | number | null | undefined>): Observable<boolean> {
    const params: Record<string, string> = {};
    for (const [k, v] of Object.entries(filter)) {
      if (v !== null && v !== undefined && v !== '') params[k] = String(v);
    }
    return this.autoExcel.export(sqlSeq, params).pipe(
      map((outcome) => {
        if (outcome.kind === 'file') {
          this.download(outcome.blob, outcome.fileName);
          return true;
        }
        if (outcome.kind === 'empty') {
          this.message.warning(this.i18n.t('common.noData', 'Không có dữ liệu'));
        } else {
          this.message.error(outcome.message || this.i18n.t('common.exportFail', 'Xuất Excel thất bại!'));
        }
        return false;
      }),
    );
  }

  private download(blob: Blob, fileName: string): void {
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = fileName;
    a.click();
    URL.revokeObjectURL(url);
  }
}
