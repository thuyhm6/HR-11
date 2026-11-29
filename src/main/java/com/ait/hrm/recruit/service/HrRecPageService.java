package com.ait.hrm.recruit.service;

import com.ait.hrm.recruit.dto.HrRecEmployeeDto;
import com.ait.hrm.recruit.dto.HrRecSearchDto;
import com.ait.hrm.recruit.dto.HrRecTypeUpdateDto;
import com.ait.sy.sys.dto.ApiResponse;
import org.springframework.core.io.Resource;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.Map;

/** Hồ sơ ứng viên: nhập hồ sơ (addRecPageHub), chọn lọc (resumeSelection), tra cứu (resumeSearch). */
public interface HrRecPageService {

    /** Tên file CV đã lưu + đường dẫn thực tế để controller trả về khi download. */
    record CvFile(Resource resource, String fileName) {}

    ApiResponse<List<HrRecEmployeeDto>> getRecPageList(HrRecSearchDto criteria);

    ApiResponse<HrRecEmployeeDto> getRecPageDetail(String recEmployeeNo);

    /** Thêm mới / sửa hồ sơ - cpnyId quyết định mẫu nhập (HTSV / HAE) giống bản JSP gốc. Trả về REC_EMPLOYEE_NO. */
    ApiResponse<String> saveRecPage(HrRecEmployeeDto dto, String cpnyId);

    ApiResponse<Void> deleteRecPage(String recEmployeeNo);

    /** Lưu file CV đính kèm (chưa gắn vào hồ sơ) - trả về filePath + fileName để gửi kèm khi lưu hồ sơ. */
    ApiResponse<Map<String, String>> uploadCv(MultipartFile file);

    /** Upload CV hàng loạt: tên file (bỏ phần mở rộng) = số giấy tờ (CERT_NUMBER) của ứng viên. */
    ApiResponse<Map<String, Object>> uploadCvBatch(List<MultipartFile> files);

    CvFile loadCv(String recEmployeeNo);

    /** Import danh sách ứng viên từ Excel (frontend đọc file bằng SheetJS rồi gửi JSON). */
    ApiResponse<Integer> importRecPages(List<HrRecEmployeeDto> list);

    ApiResponse<List<HrRecEmployeeDto>> getResumeSelectionList(HrRecSearchDto criteria);

    ApiResponse<Integer> updateRecType(HrRecTypeUpdateDto dto);

    ApiResponse<List<HrRecEmployeeDto>> getResumeSearchList(HrRecSearchDto criteria);
}
