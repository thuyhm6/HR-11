import { NzTreeNode, NzTreeNodeOptions } from 'ng-zorro-antd/core/tree';
import { NzTreeComponent } from 'ng-zorro-antd/tree';

/** Một dòng phòng ban dạng phẳng (id / text / parent) - API arSupervisor/departments. */
export interface FlatDept {
  id: string;
  text: string;
  parent: string;
}

/**
 * Đóng toàn bộ node của nz-tree. Cần gọi kèm khi set nzExpandedKeys = [] vì nz-tree chỉ dùng nzExpandedKeys để mở thêm,
 * không đóng các node đang mở.
 */
export function collapseAllTreeNodes(tree: NzTreeComponent | undefined): void {
  const collapse = (nodes: NzTreeNode[]) => nodes.forEach((n) => {
    collapse(n.children);
    n.isExpanded = false;
  });
  collapse(tree?.getTreeNodes() ?? []);
}

/** Ghép danh sách phòng ban phẳng thành cây cho nz-tree-select. */
export function buildDeptTree(list: FlatDept[]): NzTreeNodeOptions[] {
  const map = new Map<string, NzTreeNodeOptions & { parent: string }>();
  list.forEach((d) => map.set(d.id, { title: d.text, key: d.id, parent: d.parent, children: [] }));
  const roots: NzTreeNodeOptions[] = [];
  map.forEach((node) => {
    if (node.parent && node.parent !== '0' && map.has(node.parent)) map.get(node.parent)!.children!.push(node);
    else roots.push(node);
  });
  map.forEach((node) => (node.isLeaf = !node.children?.length));
  return roots;
}
