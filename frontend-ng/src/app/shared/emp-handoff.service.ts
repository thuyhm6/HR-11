import { Injectable } from '@angular/core';
import { Observable, Subject, defer, filter, map, merge, of } from 'rxjs';

/** Nhân viên được chuyển từ trang này sang trang khác khi mở tab. */
export interface EmpHandoff {
  personId: string;
  empId: string;
  localName: string;
}

/**
 * Chuyển nhân viên đang xem sang tab khác (bản JSP truyền PERSON_ID trên URL). Không dùng query string vì TabService coi
 * URL khác nhau là tab khác nhau.
 * - Trang gửi: gọi send(path, emp) TRƯỚC TabService.openTab(path, ...).
 * - Trang nhận: receive(path) - nhận ngay nếu đã có sẵn lúc mở tab, và nhận tiếp các lần sau khi tab vẫn đang mở.
 */
@Injectable({ providedIn: 'root' })
export class EmpHandoffService {
  private readonly pending = new Map<string, EmpHandoff>();
  private readonly sent$ = new Subject<string>();

  send(path: string, emp: EmpHandoff): void {
    this.pending.set(path, emp);
    this.sent$.next(path);
  }

  /** Có nhân viên đang chờ trang path nhận không (để bỏ qua bước tải mặc định của trang đó). */
  has(path: string): boolean {
    return this.pending.has(path);
  }

  receive(path: string): Observable<EmpHandoff> {
    return defer(() => merge(of(path), this.sent$)).pipe(
      filter((p) => p === path && this.pending.has(path)),
      map(() => {
        const emp = this.pending.get(path)!;
        this.pending.delete(path);
        return emp;
      }),
    );
  }
}
