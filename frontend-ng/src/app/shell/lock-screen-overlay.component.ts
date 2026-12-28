import { CommonModule } from '@angular/common';
import { HttpErrorResponse } from '@angular/common/http';
import { Component, CUSTOM_ELEMENTS_SCHEMA, ElementRef, Input, signal, ViewChild } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { CurrentUser } from '../auth/auth.model';
import { AuthService } from '../auth/auth.service';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { LockScreenService, UnlockResult } from './lock-screen.service';

/** Bản Angular của "Lock Screen Overlay" trong fragments/topbar.html. */
@Component({
  selector: 'app-lock-screen-overlay',
  standalone: true,
  imports: [CommonModule, FormsModule, NzInputModule, NzButtonModule, TranslatePipe],
  templateUrl: './lock-screen-overlay.component.html',
  styleUrl: './lock-screen-overlay.component.css',
  schemas: [CUSTOM_ELEMENTS_SCHEMA],
})
export class LockScreenOverlayComponent {
  @ViewChild('pwdInput') pwdInput?: ElementRef<HTMLInputElement>;
  @Input() user: CurrentUser | null = null;

  password = '';
  showPassword = false;
  readonly loading = signal(false);
  readonly errorMessage = signal<string | null>(null);

  constructor(
    readonly lockScreen: LockScreenService,
    private readonly auth: AuthService,
    private readonly i18n: I18nService,
  ) {}

  resolveUserPhotoUrl(photoUrl: string | null | undefined): string {
    const fallback = '/assets/images/users/dummy-avatar.jpg';
    const normalized = photoUrl?.trim();
    if (!normalized) return fallback;
    if (/^(https?:)?\/\//i.test(normalized) || normalized.startsWith('data:')) return normalized;
    return '/' + normalized.replace(/^\/+/, '');
  }

  togglePasswordVisibility(): void {
    this.showPassword = !this.showPassword;
  }

  async onUnlock(): Promise<void> {
    if (this.loading()) return;
    // Không trim: mật khẩu phải được gửi nguyên văn như ở màn hình đăng nhập.
    const pwd = this.password;
    if (!pwd.trim()) {
      this.showError('wrongPassword');
      return;
    }

    this.loading.set(true);
    this.errorMessage.set(null);
    try {
      let result = await this.lockScreen.unlock(pwd);
      if (result === 'sessionExpired') result = await this.relogin(pwd);
      if (result === 'success') {
        this.password = '';
      } else {
        this.showError(result);
      }
    } finally {
      this.loading.set(false);
    }
  }

  /**
   * Session server đã hết hạn trong lúc khóa (vd: máy sleep quá 30 phút): đăng nhập lại bằng chính
   * user đang khóa + mật khẩu vừa nhập để tạo session mới, giữ nguyên các tab đang mở.
   */
  private async relogin(password: string): Promise<UnlockResult> {
    const username = this.user?.username;
    if (!username) return 'error';
    try {
      const res = await this.auth.login({ username, password, lang: this.i18n.currentLang() });
      if (!res.success) return 'wrongPassword';
      this.lockScreen.release();
      return 'success';
    } catch (err) {
      return err instanceof HttpErrorResponse && err.status === 401 ? 'wrongPassword' : 'error';
    }
  }

  private showError(result: UnlockResult): void {
    if (result === 'wrongPassword') {
      this.password = '';
      this.errorMessage.set(this.i18n.t('topbar.lockScreen.wrongPassword', 'Mật khẩu không đúng, vui lòng thử lại'));
    } else {
      // Lỗi mạng/hệ thống: giữ lại mật khẩu đã nhập để người dùng bấm thử lại.
      this.errorMessage.set(this.i18n.t('topbar.lockScreen.verifyError', 'Có lỗi xảy ra, vui lòng thử lại'));
    }
    this.pwdInput?.nativeElement.focus();
  }

  onKeydown(event: KeyboardEvent): void {
    if (event.key === 'Enter') this.onUnlock();
  }
}
