package com.ait.hrm.empinfo.service;

import com.ait.ess.empinfo.dto.EssFileDto;
import com.ait.hrm.empinfo.dto.PersonalInfoEditDto;
import com.ait.hrm.empinfo.model.HrSpecialMatter;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

/**
 * Các chức năng "Cập nhật" mở từ trang Tổng hợp thông tin nhân viên (/view-personal-info).
 * Mọi method đều kiểm tra quyền sửa: ném AccessDeniedException nếu không có quyền, IllegalArgumentException nếu dữ liệu
 * đầu vào không hợp lệ, NoSuchElementException nếu không tìm thấy nhân viên / bản ghi.
 */
public interface HrPersonalInfoEditService {

    /** Loại bản ghi con quản lý trong popup (danh sách + form + file đính kèm). */
    String TYPE_LANGUAGE = "language";
    String TYPE_SPECIAL = "special";
    String TYPE_DOCUMENT = "document";

    PersonalInfoEditDto.Basic getBasic(String personId);

    void saveBasic(PersonalInfoEditDto.Basic basic);

    PersonalInfoEditDto.Profile getProfile(String personId);

    void saveProfile(PersonalInfoEditDto.Profile profile);

    /** Danh sách bản ghi: List of Language | HrSpecialMatter | Document tùy type. */
    List<?> getRecords(String type, String personId);

    /** Thêm (chưa có số) hoặc sửa. @return số bản ghi vừa lưu */
    String saveLanguage(PersonalInfoEditDto.Language language);

    String saveSpecial(HrSpecialMatter matter);

    String saveDocument(PersonalInfoEditDto.Document document);

    int deleteRecords(String type, String personId, List<String> recordNos);

    List<EssFileDto> getFiles(String type, String personId, String recordNo);

    int uploadFiles(String type, String personId, String recordNo, List<MultipartFile> files);

    int deleteFiles(String type, String personId, String recordNo, List<String> fileNos);
}
