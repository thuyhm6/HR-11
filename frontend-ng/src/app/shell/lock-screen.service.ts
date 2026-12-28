import { HttpClient, HttpErrorResponse } from '@angular/common/http';
import { Injectable, signal } from '@angular/core';
import { firstValueFrom } from 'rxjs';

const VERIFY_PASSWORD_URL = '/password/api/verify-old-password';
const IDLE_TIMEOUT_MS = 30 * 60 * 1000;
const ACTIVITY_EVENTS = ['mousemove', 'keydown', 'click', 'scroll', 'touchstart', 'wheel'] as const;
/** Lưu trạng thái khóa vào sessionStorage để F5 không "quên khóa" - reload lại vẫn phải nhập mật khẩu. */
const STORAGE_KEY = 'hr.lockScreen.state';

export type UnlockResult = 'success' | 'wrongPassword' | 'sessionExpired' | 'error';

interface PersistedState {
  locked: boolean;
  auto: boolean;
}

function readPersistedState(): PersistedState {
  try {
    const raw = sessionStorage.getItem(STORAGE_KEY);
    if (!raw) return { locked: false, auto: false };
    const parsed = JSON.parse(raw);
    return { locked: !!parsed.locked, auto: !!parsed.auto };
  } catch {
    return { locked: false, auto: false };
  }
}

/**
 * Xoá cờ khóa đã lưu - gọi khi logout (AuthService.logout) để tránh phiên đăng nhập MỚI (cùng tab,
 * sau khi logout rồi login lại) bị hiện overlay khóa ngay dù chưa hề bị khóa ở phiên mới này.
 */
export function clearLockScreenState(): void {
  try {
    sessionStorage.removeItem(STORAGE_KEY);
  } catch {
    // bỏ qua nếu sessionStorage bị chặn
  }
}

/**
 * Bản Angular của "LOCK SCREEN" trong fragments/topbar.html - tính năng này bị comment out (chưa
 * bật) ở bản Thymeleaf gốc nên đây là lần đầu được kích hoạt, không phải port 1:1 hành vi đã chạy.
 * Idle timer 30 phút; xác thực mở khóa dùng lại nguyên POST /password/api/verify-old-password.
 * Trạng thái khóa được lưu ở sessionStorage: nếu người dùng F5/mở lại tab khi đang khóa, session
 * (cookie) vẫn còn hiệu lực nhưng overlay khóa phải hiện lại ngay, không được vào thẳng ứng dụng.
 */
@Injectable({ providedIn: 'root' })
export class LockScreenService {
  private readonly persisted = readPersistedState();

  readonly locked = signal(this.persisted.locked);
  readonly autoLocked = signal(this.persisted.auto);

  private idleTimer: ReturnType<typeof setTimeout> | null = null;
  private started = false;
  private readonly onActivity = () => {
    if (!this.locked()) this.resetIdleTimer();
  };

  constructor(private readonly http: HttpClient) {}

  start(): void {
    if (this.started) return;
    this.started = true;
    ACTIVITY_EVENTS.forEach((evt) => document.addEventListener(evt, this.onActivity, { passive: true }));
    if (!this.locked()) this.resetIdleTimer();
  }

  stop(): void {
    if (!this.started) return;
    this.started = false;
    ACTIVITY_EVENTS.forEach((evt) => document.removeEventListener(evt, this.onActivity));
    this.clearIdleTimer();
  }

  lock(auto = false): void {
    if (this.locked()) return;
    this.clearIdleTimer();
    this.autoLocked.set(auto);
    this.locked.set(true);
    this.persistState(true, auto);
  }

  /**
   * Xác thực mật khẩu với session hiện tại. Phân biệt rõ "sai mật khẩu" với "session hết hạn": khi
   * session đã hết hạn, backend redirect về /login nên request nhận HTML (status 200, parse JSON lỗi)
   * - KHÔNG được coi là sai mật khẩu.
   */
  async unlock(password: string): Promise<UnlockResult> {
    const body = new URLSearchParams();
    body.set('oldPassword', password);
    try {
      const res = await firstValueFrom(
        this.http.post<{ success: boolean; message?: string }>(VERIFY_PASSWORD_URL, body.toString(), {
          withCredentials: true,
          headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        })
      );
      if (!res?.success) return 'wrongPassword';
      this.release();
      return 'success';
    } catch (err) {
      const status = err instanceof HttpErrorResponse ? err.status : 0;
      // 200: nhận HTML trang login do bị redirect; 400/401: API báo không còn user trong session.
      return status === 200 || status === 400 || status === 401 ? 'sessionExpired' : 'error';
    }
  }

  /** Bỏ khóa màn hình và đếm lại thời gian không thao tác - gọi sau khi mật khẩu đã được xác thực. */
  release(): void {
    this.locked.set(false);
    this.persistState(false, false);
    this.resetIdleTimer();
  }

  private resetIdleTimer(): void {
    this.clearIdleTimer();
    this.idleTimer = setTimeout(() => this.lock(true), IDLE_TIMEOUT_MS);
  }

  private clearIdleTimer(): void {
    if (this.idleTimer) {
      clearTimeout(this.idleTimer);
      this.idleTimer = null;
    }
  }

  private persistState(locked: boolean, auto: boolean): void {
    try {
      if (locked) {
        sessionStorage.setItem(STORAGE_KEY, JSON.stringify({ locked, auto }));
      } else {
        sessionStorage.removeItem(STORAGE_KEY);
      }
    } catch {
      // sessionStorage có thể bị chặn (chế độ ẩn danh nghiêm ngặt...) - bỏ qua, không ảnh hưởng luồng khóa trong bộ nhớ.
    }
  }
}
