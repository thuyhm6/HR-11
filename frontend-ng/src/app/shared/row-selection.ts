import { computed, signal } from '@angular/core';
import { Observable, catchError, concatMap, from, map, of, reduce } from 'rxjs';

/**
 * Trạng thái tick chọn dòng (checkbox) của nz-table, nhận diện dòng theo khóa chính `idOf`.
 * "Chọn tất cả" chỉ áp dụng trên các dòng của trang đang hiển thị (truyền `table.data`).
 */
export class RowSelection<T> {
  private readonly picked = signal<ReadonlyMap<number, T>>(new Map());

  readonly rows = computed(() => [...this.picked().values()]);
  readonly count = computed(() => this.picked().size);

  constructor(private readonly idOf: (row: T) => number) {}

  isChecked(row: T): boolean {
    return this.picked().has(this.idOf(row));
  }

  allChecked(pageRows: readonly T[]): boolean {
    return pageRows.length > 0 && pageRows.every((r) => this.isChecked(r));
  }

  someChecked(pageRows: readonly T[]): boolean {
    return !this.allChecked(pageRows) && pageRows.some((r) => this.isChecked(r));
  }

  toggle(row: T, checked: boolean): void {
    this.toggleAll([row], checked);
  }

  toggleAll(pageRows: readonly T[], checked: boolean): void {
    const next = new Map(this.picked());
    pageRows.forEach((r) => (checked ? next.set(this.idOf(r), r) : next.delete(this.idOf(r))));
    this.picked.set(next);
  }

  clear(): void {
    this.picked.set(new Map());
  }

  /** Xóa lần lượt các dòng đã tick, trả về số dòng xóa thất bại (0 = thành công toàn bộ). */
  deleteAll(deleteOne: (id: number) => Observable<unknown>): Observable<number> {
    return from(this.rows()).pipe(
      concatMap((row) => deleteOne(this.idOf(row)).pipe(map(() => 0), catchError(() => of(1)))),
      reduce((failed, n) => failed + n, 0),
    );
  }
}
