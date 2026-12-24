import { Component, OnInit, computed, signal, viewChild } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute } from '@angular/router';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzTreeNodeOptions } from 'ng-zorro-antd/core/tree';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzSpinModule } from 'ng-zorro-antd/spin';
import { NzFormatEmitEvent, NzTreeComponent, NzTreeModule } from 'ng-zorro-antd/tree';
import { Subscription } from 'rxjs';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { buildDeptTree, collapseAllTreeNodes } from '../shared/dept-tree.util';
import { OrgTreeBusinessPanelComponent } from './org-tree-business-panel.component';
import { OrgTreeListPanelComponent } from './org-tree-list-panel.component';
import { OrgCommonTreeNodeDto, OrgResumeOption, OrgTreeTargetRel } from './view-common-org-tree-info.model';
import { ViewCommonOrgTreeInfoService } from './view-common-org-tree-info.service';

const TITLES: Record<OrgTreeTargetRel, [string, string]> = {
  viewChangeInfoList: ['org.title.UPDATE_CHECK', 'Kiểm tra thay đổi'],
  viewOrgChangePanel: ['org.title.ORG_RESUME', 'Lý lịch tổ chức'],
  viewBusinessManagerInfo: ['org.title.DEPT_SERVICE_MANAGE', 'Quản lý nghiệp vụ'],
};

const I18N_KEYS = [
  ...Object.values(TITLES).map(([key]) => key),
  'org.title.VERSION_NAME', 'org.title.dept', 'org.title.SELECT', 'org.title.OPEN_ALL', 'org.title.CLOSE_ALL',
  'org.title.INPUT_SELECTINFO', 'orgCompose.msg.noOrgData', 'common.selectOne', 'common.noData', 'common.loadFail',
];

/**
 * Chuyển từ /org/orgManage/viewCommonOrgTreeInfo?targetRel=... (JSP + zTree): cây tổ chức theo phiên bản bên trái, màn
 * hình con bên phải. targetRel lấy từ data của route - mỗi giá trị là 1 route riêng vì TabRouteReuseStrategy dùng chung
 * component cho các tab cùng route (chỉ khác query string), sẽ mất state khi chuyển tab.
 */
@Component({
  selector: 'app-view-common-org-tree-info',
  standalone: true,
  imports: [
    FormsModule, NzButtonModule, NzCardModule, NzInputModule, NzSelectModule, NzSpinModule, NzTreeModule,
    OrgTreeBusinessPanelComponent, OrgTreeListPanelComponent, TranslatePipe,
  ],
  templateUrl: './view-common-org-tree-info.component.html',
  styleUrl: './view-common-org-tree-info.component.css',
})
export class ViewCommonOrgTreeInfoComponent implements OnInit {
  readonly targetRel: OrgTreeTargetRel;
  readonly title: [string, string];

  readonly resumes = signal<OrgResumeOption[]>([]);
  readonly resumeNo = signal<string | null>(null);
  readonly depts = signal<OrgCommonTreeNodeDto[]>([]);
  readonly loadingTree = signal(false);
  readonly treeNodes = computed<NzTreeNodeOptions[]>(() =>
    buildDeptTree(this.depts().map((d) => ({ id: d.deptNo, text: d.deptName || d.deptNo, parent: d.parentDeptNo ?? '' }))),
  );
  readonly expandedKeys = signal<string[]>([]);
  readonly selectedKeys = signal<string[]>([]);
  readonly deptNo = computed(() => this.selectedKeys()[0] ?? '');
  readonly deptName = computed(() => this.depts().find((d) => d.deptNo === this.deptNo())?.deptName ?? this.deptNo());

  searchText = '';
  readonly searchValue = signal('');
  private readonly tree = viewChild(NzTreeComponent);
  private treeSub?: Subscription;

  constructor(
    private readonly api: ViewCommonOrgTreeInfoService,
    private readonly route: ActivatedRoute,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
  ) {
    this.targetRel = this.route.snapshot.data['targetRel'];
    this.title = TITLES[this.targetRel];
  }

  ngOnInit(): void {
    void this.i18n.loadKeys(I18N_KEYS);
    const requested = this.route.snapshot.queryParamMap.get('RESUME_NO');
    this.api.getResumes().subscribe({
      next: (list) => {
        this.resumes.set(list ?? []);
        const initial = list?.find((r) => r.no === requested) ?? list?.[0];
        this.onResumeChange(initial?.no ?? null);
      },
      error: () => this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!')),
    });
  }

  onResumeChange(resumeNo: string | null): void {
    this.resumeNo.set(resumeNo);
    this.selectedKeys.set([]);
    this.searchValue.set('');
    this.depts.set([]);
    this.treeSub?.unsubscribe();
    if (!resumeNo) return;
    this.loadingTree.set(true);
    this.treeSub = this.api.getTree(resumeNo).subscribe({
      next: (list) => {
        this.depts.set(list ?? []);
        // Mặc định chỉ mở tới cấp 1 (đúng cột OPEN của getDeptTreeForResume bản gốc).
        this.expandedKeys.set((list ?? []).filter((d) => (d.deptLevel ?? 0) <= 1).map((d) => d.deptNo));
        this.loadingTree.set(false);
      },
      error: () => {
        this.loadingTree.set(false);
        this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }

  expandAll(open: boolean): void {
    this.expandedKeys.set(open ? this.depts().map((d) => d.deptNo) : []);
    if (open) return;
    collapseAllTreeNodes(this.tree());
  }

  /** Tìm gần đúng theo tên phòng ban rồi mở các nhánh chứa kết quả. */
  searchDept(): void {
    const keyword = this.searchText.trim();
    if (!keyword) {
      this.searchValue.set('');
      this.message.info(this.i18n.t('org.title.INPUT_SELECTINFO', 'Xin nhập thông tin tìm kiếm'));
      return;
    }
    const byNo = new Map(this.depts().map((d) => [d.deptNo, d]));
    const matched = this.depts().filter((d) => (d.deptName ?? '').toLowerCase().includes(keyword.toLowerCase()));
    if (matched.length === 0) this.message.info(this.i18n.t('common.noData', 'Không có dữ liệu'));
    const open = new Set(this.expandedKeys());
    for (const dept of matched) {
      const visited = new Set<string>();
      let parent = dept.parentDeptNo ? byNo.get(dept.parentDeptNo) : undefined;
      while (parent && !visited.has(parent.deptNo)) {
        visited.add(parent.deptNo);
        open.add(parent.deptNo);
        parent = parent.parentDeptNo ? byNo.get(parent.parentDeptNo) : undefined;
      }
    }
    this.searchValue.set(keyword);
    this.expandedKeys.set([...open]);
  }

  onTreeClick(event: NzFormatEmitEvent): void {
    if (event.node) this.selectedKeys.set([event.node.key]);
  }

  onExpandChange(event: NzFormatEmitEvent): void {
    // Giữ expandedKeys đúng với thao tác đóng/mở tay để lần tìm kiếm sau không mở lại nhánh đã đóng.
    const node = event.node;
    if (!node) return;
    this.expandedKeys.update((keys) => (node.isExpanded ? [...new Set([...keys, node.key])] : keys.filter((k) => k !== node.key)));
  }
}
