import { CommonModule } from '@angular/common';
import { HttpErrorResponse } from '@angular/common/http';
import { Component, OnInit, isDevMode, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { Title } from '@angular/platform-browser';
import { Router } from '@angular/router';
import { ESS_APP_TITLE } from '../shared/app-title.constants';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { LANGUAGE_OPTIONS } from '../shell/language-switcher.component';
import { AuthService } from './auth.service';
import { LoginResponse } from './auth.model';

const STORAGE_USERNAME = 'hr_remembered_username';
const STORAGE_PASSWORD = 'hr_remembered_password';
const STORAGE_REMEMBER = 'hr_remember_me';
/** Ngôn ngữ người dùng chọn lần trước ở màn hình đăng nhập - giữ lại sau khi đăng xuất (session bị hủy). */
const STORAGE_LANGUAGE = 'hr_login_language';

const I18N_KEYS = [
  'login.title', 'login.username', 'login.password', 'login.remember', 'login.button',
  'login.copyright', 'login.validate.username', 'login.validate.password',
  'login.credentials.restored', 'login.YONGHU_DENGLU.Z', 'topbar.language',
  'login.loggingIn', 'login.error.generic',
];

/** Bản Angular của login/login.html (Thymeleaf). Gọi POST /auth/api/login thay vì form-post /login. */
@Component({
  selector: 'app-login',
  standalone: true,
  imports: [CommonModule, FormsModule, TranslatePipe],
  templateUrl: './login.component.html',
  styleUrl: './login.component.css',
})
export class LoginComponent implements OnInit {
  readonly languages = LANGUAGE_OPTIONS;
  username = '';
  password = '';
  rememberMe = false;
  /** Chỉ hiện "Ghi nhớ đăng nhập" khi chạy dev (ng serve); bản build production ẩn đi. */
  readonly showRememberMe = isDevMode();

  readonly loading = signal(false);
  readonly errorMessage = signal<string | null>(null);
  readonly successMessage = signal<string | null>(null);

  constructor(
    private readonly auth: AuthService,
    private readonly router: Router,
    readonly i18n: I18nService,
    title: Title,
  ) {
    // Đăng nhập luôn vào ESS - reset title (vd. vừa đăng xuất từ tab HR Management System).
    title.setTitle(ESS_APP_TITLE);
    this.loadSavedCredentials();
  }

  async ngOnInit(): Promise<void> {
    await this.i18n.loadCurrentLanguage();
    const saved = this.readSavedLanguage();
    if (saved && saved !== this.i18n.currentLang()) {
      // Session mới (vừa đăng xuất / mở lại trình duyệt) - áp dụng lại ngôn ngữ đã chọn lần trước
      await this.applyLanguage(saved);
    } else {
      await this.i18n.loadKeys(I18N_KEYS);
    }
  }

  /** Người dùng chọn ngôn ngữ trên form - đổi locale của session, tải lại text, không reload trang. */
  async onLanguageChange(lang: string): Promise<void> {
    if (!lang || lang === this.i18n.currentLang()) return;
    this.errorMessage.set(null);
    this.successMessage.set(null);
    try {
      localStorage.setItem(STORAGE_LANGUAGE, lang);
    } catch {
      // localStorage không khả dụng - bỏ qua
    }
    await this.applyLanguage(lang);
  }

  private async applyLanguage(lang: string): Promise<void> {
    try {
      await this.i18n.switchLanguage(lang);
    } catch {
      // Lỗi gọi API đổi ngôn ngữ - giữ ngôn ngữ hiện tại
    }
    await this.i18n.loadKeys(I18N_KEYS);
  }

  private readSavedLanguage(): string | null {
    try {
      const lang = localStorage.getItem(STORAGE_LANGUAGE);
      return lang && this.languages.some((l) => l.code === lang) ? lang : null;
    } catch {
      return null;
    }
  }

  async onSubmit(): Promise<void> {
    this.errorMessage.set(null);
    this.successMessage.set(null);

    if (!this.username.trim()) {
      this.errorMessage.set(this.i18n.t('login.validate.username', 'Vui lòng nhập tên đăng nhập!'));
      return;
    }
    if (!this.password.trim()) {
      this.errorMessage.set(this.i18n.t('login.validate.password', 'Vui lòng nhập mật khẩu!'));
      return;
    }

    this.loading.set(true);
    try {
      const res = await this.auth.login({
        username: this.username.trim(),
        password: this.password,
        lang: this.i18n.currentLang(),
      });

      if (this.rememberMe) {
        localStorage.setItem(STORAGE_USERNAME, this.username.trim());
        localStorage.setItem(STORAGE_PASSWORD, this.password);
        localStorage.setItem(STORAGE_REMEMBER, 'true');
      } else {
        this.clearSavedCredentials();
      }

      this.successMessage.set(res.message);
      this.router.navigateByUrl(res.redirectUrl || '/dashboard');
    } catch (err) {
      const body = (err as HttpErrorResponse)?.error as LoginResponse | undefined;
      this.errorMessage.set(body?.message ?? this.i18n.t('login.error.generic', 'Có lỗi xảy ra. Vui lòng thử lại sau.'));
    } finally {
      this.loading.set(false);
    }
  }

  onRememberMeChange(): void {
    if (!this.rememberMe) {
      this.clearSavedCredentials();
    }
  }

  private loadSavedCredentials(): void {
    try {
      if (!this.showRememberMe) {
        // Bản production: không khôi phục, đồng thời xóa thông tin đăng nhập cũ còn lưu trong trình duyệt
        this.clearSavedCredentials();
        return;
      }
      const savedUsername = localStorage.getItem(STORAGE_USERNAME);
      const savedPassword = localStorage.getItem(STORAGE_PASSWORD);
      const remembered = localStorage.getItem(STORAGE_REMEMBER);
      if (savedUsername && remembered === 'true') {
        this.username = savedUsername;
        this.password = savedPassword ?? '';
        this.rememberMe = true;
        this.successMessage.set(this.i18n.t('login.credentials.restored', 'Đã khôi phục thông tin đăng nhập đã lưu'));
      }
    } catch {
      // localStorage không khả dụng (private mode...) - bỏ qua
    }
  }

  private clearSavedCredentials(): void {
    localStorage.removeItem(STORAGE_USERNAME);
    localStorage.removeItem(STORAGE_PASSWORD);
    localStorage.removeItem(STORAGE_REMEMBER);
  }
}
