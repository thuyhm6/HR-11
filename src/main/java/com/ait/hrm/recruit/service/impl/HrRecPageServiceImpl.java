package com.ait.hrm.recruit.service.impl;

import com.ait.hrm.recruit.dto.HrRecEmployeeDto;
import com.ait.hrm.recruit.dto.HrRecSearchDto;
import com.ait.hrm.recruit.dto.HrRecTypeUpdateDto;
import com.ait.hrm.recruit.mapper.HrRecPageMapper;
import com.ait.hrm.recruit.service.HrRecPageService;
import com.ait.sy.sys.dto.ApiResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.FileSystemResource;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.interceptor.TransactionAspectSupport;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.ResolverStyle;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

/**
 * Chuyển từ AddRecPageHubSerImpl / ResumeSelectionSerImpl / ResumeSearchSerImpl (Hanwha_HTSV).
 * <ul>
 *   <li>File CV lưu ở {app.file.upload.path}/recFiles/ (bản cũ lưu trong webapp /resources/temp/recFiles/) -
 *       FILE_PATH lưu đường dẫn tương đối "recFiles/&lt;uuid&gt;.&lt;ext&gt;".</li>
 *   <li>Bỏ bước "DELETE REC_EMPLOYEE WHERE EMP_NAME IS NULL" mỗi lần mở trang (dọn dòng trống do import Excel cũ):
 *       import mới bỏ qua dòng không có họ tên và danh sách lọc EMP_NAME IS NOT NULL.</li>
 * </ul>
 */
@Service
public class HrRecPageServiceImpl implements HrRecPageService {

    private static final Logger log = LoggerFactory.getLogger(HrRecPageServiceImpl.class);

    /** Mã lỗi trả về frontend (frontend tự dịch qua messages*.properties). */
    static final String ERR_SYSTEM = "SYSTEM_ERROR";
    static final String ERR_NOT_FOUND = "NOT_FOUND";
    static final String ERR_NAME_REQUIRED = "EMP_NAME_REQUIRED";
    static final String ERR_CV_REQUIRED = "CV_REQUIRED";
    static final String ERR_INVALID_DATE = "INVALID_DATE";
    static final String ERR_INVALID_NUMBER = "INVALID_NUMBER";
    static final String ERR_FILE_EMPTY = "FILE_EMPTY";
    static final String ERR_FILE_TOO_LARGE = "FILE_TOO_LARGE";
    static final String ERR_FILE_TYPE = "FILE_TYPE_NOT_ALLOWED";
    static final String ERR_NO_SELECTION = "NO_SELECTION";
    static final String ERR_INVALID_TYPE = "INVALID_REC_TYPE";

    static final String CPNY_HTSV = "HTSV";
    static final String CPNY_HAE = "HAE";

    private static final String REC_DIR = "recFiles";
    /** Tiền tố FILE_PATH của dữ liệu cũ (Hanwha_HTSV lưu trong webapp). */
    private static final String LEGACY_PREFIX = "/resources/temp/";
    private static final long MAX_FILE_SIZE = 20L * 1024L * 1024L;
    private static final Set<String> ALLOWED_EXT = Set.of(
            ".pdf", ".doc", ".docx", ".xls", ".xlsx", ".ppt", ".pptx", ".hwp", ".txt",
            ".jpg", ".jpeg", ".png", ".gif", ".bmp", ".zip", ".rar", ".7z");
    private static final DateTimeFormatter DMY = DateTimeFormatter.ofPattern("dd/MM/uuuu")
            .withResolverStyle(ResolverStyle.STRICT);

    @Value("${app.file.upload.path:D:/source/VHR/HTSV_HR/resources/fileUpload}")
    private String fileUploadPath;

    @Autowired
    private HrRecPageMapper mapper;

    // ════════════════════ addRecPageHub ════════════════════

    @Override
    @Transactional(readOnly = true)
    public ApiResponse<List<HrRecEmployeeDto>> getRecPageList(HrRecSearchDto criteria) {
        log.info("getRecPageList - keyword={}, postType={}, edu={}, lang={}", criteria.getKeyword(),
                criteria.getPostTypeCode(), criteria.getFinalEduCode(), criteria.getLanguageAbility());
        try {
            List<HrRecEmployeeDto> list = mapper.selectRecPageList(criteria);
            log.info("getRecPageList - {} dòng", list.size());
            return ApiResponse.success(list);
        } catch (Exception e) {
            log.error("Lỗi lấy danh sách hồ sơ ứng viên: {}", e.getMessage(), e);
            return ApiResponse.error(ERR_SYSTEM, e.getMessage());
        }
    }

    @Override
    @Transactional(readOnly = true)
    public ApiResponse<HrRecEmployeeDto> getRecPageDetail(String recEmployeeNo) {
        log.info("getRecPageDetail - recEmployeeNo={}", recEmployeeNo);
        try {
            HrRecEmployeeDto dto = mapper.selectRecPageDetail(recEmployeeNo);
            if (dto == null) {
                return ApiResponse.error(ERR_NOT_FOUND, "Không tìm thấy hồ sơ " + recEmployeeNo);
            }
            return ApiResponse.success(dto);
        } catch (Exception e) {
            log.error("Lỗi lấy chi tiết hồ sơ ứng viên {}: {}", recEmployeeNo, e.getMessage(), e);
            return ApiResponse.error(ERR_SYSTEM, e.getMessage());
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public ApiResponse<String> saveRecPage(HrRecEmployeeDto dto, String cpnyId) {
        log.info("saveRecPage - recEmployeeNo={}, name={}, cpny={}", dto.getRecEmployeeNo(), dto.getEmpName(), cpnyId);
        try {
            String err = validateRecPage(dto);
            if (err != null) {
                return ApiResponse.error(err, err);
            }
            // HTSV bắt buộc đính kèm CV (addEditRecPageInfoHub)
            if (CPNY_HTSV.equals(cpnyId) && !StringUtils.hasText(dto.getFilePath())) {
                return ApiResponse.error(ERR_CV_REQUIRED, "Vui lòng đính kèm CV");
            }
            if (!StringUtils.hasText(dto.getRecEmployeeNo())) {
                dto.setRecEmployeeNo(mapper.selectNextRecEmployeeNo());
                mapper.insertRecPage(dto);
                log.info("saveRecPage - đã thêm hồ sơ {}", dto.getRecEmployeeNo());
                return ApiResponse.success("ADDED", dto.getRecEmployeeNo());
            }
            // Mẫu HAE chỉ dùng khi đăng nhập công ty HAE; các công ty khác dùng mẫu HTSV (giống frontend)
            int updated = CPNY_HAE.equals(cpnyId) ? mapper.updateRecPageHae(dto) : mapper.updateRecPageHtsv(dto);
            if (updated == 0) {
                return ApiResponse.error(ERR_NOT_FOUND, "Không tìm thấy hồ sơ " + dto.getRecEmployeeNo());
            }
            return ApiResponse.success("UPDATED", dto.getRecEmployeeNo());
        } catch (Exception e) {
            log.error("Lỗi lưu hồ sơ ứng viên {}: {}", dto.getRecEmployeeNo(), e.getMessage(), e);
            TransactionAspectSupport.currentTransactionStatus().setRollbackOnly();
            return ApiResponse.error(ERR_SYSTEM, e.getMessage());
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public ApiResponse<Void> deleteRecPage(String recEmployeeNo) {
        log.info("deleteRecPage - recEmployeeNo={}", recEmployeeNo);
        try {
            if (!StringUtils.hasText(recEmployeeNo)) {
                return ApiResponse.error(ERR_NO_SELECTION, "Chưa chọn hồ sơ");
            }
            if (mapper.deleteRecPage(recEmployeeNo) == 0) {
                return ApiResponse.error(ERR_NOT_FOUND, "Không tìm thấy hồ sơ " + recEmployeeNo);
            }
            return ApiResponse.success("DELETED");
        } catch (Exception e) {
            log.error("Lỗi xóa hồ sơ ứng viên {}: {}", recEmployeeNo, e.getMessage(), e);
            TransactionAspectSupport.currentTransactionStatus().setRollbackOnly();
            return ApiResponse.error(ERR_SYSTEM, e.getMessage());
        }
    }

    // ════════════════════ File CV ════════════════════

    @Override
    public ApiResponse<Map<String, String>> uploadCv(MultipartFile file) {
        log.info("uploadCv - file={}", file == null ? null : file.getOriginalFilename());
        try {
            String err = checkFile(file);
            if (err != null) {
                return ApiResponse.error(err, err);
            }
            return ApiResponse.success(storeFile(file));
        } catch (Exception e) {
            log.error("Lỗi upload CV: {}", e.getMessage(), e);
            return ApiResponse.error(ERR_SYSTEM, e.getMessage());
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public ApiResponse<Map<String, Object>> uploadCvBatch(List<MultipartFile> files) {
        log.info("uploadCvBatch - {} file", files == null ? 0 : files.size());
        if (files == null || files.isEmpty()) {
            return ApiResponse.error(ERR_FILE_EMPTY, ERR_FILE_EMPTY);
        }
        try {
            int matched = 0;
            List<String> unmatched = new ArrayList<>();
            for (MultipartFile file : files) {
                if (checkFile(file) != null) {
                    unmatched.add(file == null ? "" : file.getOriginalFilename());
                    continue;
                }
                Map<String, String> stored = storeFile(file);
                String name = stored.get("fileName");
                int dot = name.indexOf('.');
                String certNumber = (dot > 0 ? name.substring(0, dot) : name).trim();
                int rows = mapper.updateCvByCertNumber(certNumber, stored.get("filePath"), name);
                if (rows > 0) {
                    matched += rows;
                } else {
                    unmatched.add(name);
                }
            }
            Map<String, Object> result = new HashMap<>();
            result.put("matched", matched);
            result.put("unmatched", unmatched);
            log.info("uploadCvBatch - gắn {} hồ sơ, {} file không khớp", matched, unmatched.size());
            return ApiResponse.success(result);
        } catch (Exception e) {
            log.error("Lỗi upload CV hàng loạt: {}", e.getMessage(), e);
            TransactionAspectSupport.currentTransactionStatus().setRollbackOnly();
            return ApiResponse.error(ERR_SYSTEM, e.getMessage());
        }
    }

    @Override
    @Transactional(readOnly = true)
    public CvFile loadCv(String recEmployeeNo) {
        log.info("loadCv - recEmployeeNo={}", recEmployeeNo);
        try {
            HrRecEmployeeDto dto = mapper.selectRecPageDetail(recEmployeeNo);
            if (dto == null || !StringUtils.hasText(dto.getFilePath())) {
                return null;
            }
            Path base = Paths.get(fileUploadPath).toAbsolutePath().normalize();
            String stored = dto.getFilePath().replace('\\', '/');
            if (stored.startsWith(LEGACY_PREFIX)) {
                stored = stored.substring(LEGACY_PREFIX.length());
            }
            while (stored.startsWith("/")) {
                stored = stored.substring(1);
            }
            Path target = base.resolve(stored).normalize();
            // Chặn path traversal: file phải nằm trong thư mục upload
            if (!target.startsWith(base) || !Files.isRegularFile(target)) {
                log.warn("loadCv - không tìm thấy file {} của hồ sơ {}", target, recEmployeeNo);
                return null;
            }
            String name = StringUtils.hasText(dto.getFileName()) ? dto.getFileName() : target.getFileName().toString();
            return new CvFile(new FileSystemResource(target), name);
        } catch (Exception e) {
            log.error("Lỗi đọc file CV hồ sơ {}: {}", recEmployeeNo, e.getMessage(), e);
            return null;
        }
    }

    // ════════════════════ Import Excel ════════════════════

    @Override
    @Transactional(rollbackFor = Exception.class)
    public ApiResponse<Integer> importRecPages(List<HrRecEmployeeDto> list) {
        log.info("importRecPages - {} dòng", list == null ? 0 : list.size());
        if (list == null || list.isEmpty()) {
            return ApiResponse.error(ERR_NO_SELECTION, ERR_NO_SELECTION);
        }
        int row = 0;
        try {
            int count = 0;
            for (HrRecEmployeeDto dto : list) {
                row++;
                if (dto == null || !StringUtils.hasText(dto.getEmpName())) {
                    continue;
                }
                String err = validateRecPage(dto);
                if (err != null) {
                    TransactionAspectSupport.currentTransactionStatus().setRollbackOnly();
                    return ApiResponse.error(err, String.valueOf(row));
                }
                dto.setRecEmployeeNo(mapper.selectNextRecEmployeeNo());
                dto.setFilePath(null);
                dto.setFileName(null);
                mapper.insertRecPage(dto);
                count++;
            }
            log.info("importRecPages - đã thêm {} hồ sơ", count);
            return ApiResponse.success("IMPORTED", count);
        } catch (Exception e) {
            log.error("Lỗi import hồ sơ ứng viên tại dòng {}: {}", row, e.getMessage(), e);
            TransactionAspectSupport.currentTransactionStatus().setRollbackOnly();
            return ApiResponse.error(ERR_SYSTEM, "Row " + row + ": " + e.getMessage());
        }
    }

    // ════════════════════ resumeSelection ════════════════════

    @Override
    @Transactional(readOnly = true)
    public ApiResponse<List<HrRecEmployeeDto>> getResumeSelectionList(HrRecSearchDto criteria) {
        if (!StringUtils.hasText(criteria.getRecType())) {
            criteria.setRecType(HrRecEmployeeDto.REC_TYPE_NEW); // bản gốc mặc định seach_TYPE = 0
        }
        log.info("getResumeSelectionList - keyword={}, recType={}", criteria.getKeyword(), criteria.getRecType());
        try {
            List<HrRecEmployeeDto> list = mapper.selectResumeSelectionList(criteria);
            log.info("getResumeSelectionList - {} dòng", list.size());
            return ApiResponse.success(list);
        } catch (Exception e) {
            log.error("Lỗi lấy danh sách chọn lọc hồ sơ: {}", e.getMessage(), e);
            return ApiResponse.error(ERR_SYSTEM, e.getMessage());
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public ApiResponse<Integer> updateRecType(HrRecTypeUpdateDto dto) {
        log.info("updateRecType - recType={}, count={}", dto.getRecType(),
                dto.getRecEmployeeNos() == null ? 0 : dto.getRecEmployeeNos().size());
        if (dto.getRecEmployeeNos() == null || dto.getRecEmployeeNos().isEmpty()) {
            return ApiResponse.error(ERR_NO_SELECTION, ERR_NO_SELECTION);
        }
        if (!HrRecEmployeeDto.REC_TYPE_ARRANGE.equals(dto.getRecType())
                && !HrRecEmployeeDto.REC_TYPE_BACKUP.equals(dto.getRecType())) {
            return ApiResponse.error(ERR_INVALID_TYPE, ERR_INVALID_TYPE);
        }
        try {
            int count = 0;
            for (String no : dto.getRecEmployeeNos()) {
                count += mapper.updateRecType(no, dto.getRecType());
            }
            return ApiResponse.success("UPDATED", count);
        } catch (Exception e) {
            log.error("Lỗi cập nhật trạng thái hồ sơ: {}", e.getMessage(), e);
            TransactionAspectSupport.currentTransactionStatus().setRollbackOnly();
            return ApiResponse.error(ERR_SYSTEM, e.getMessage());
        }
    }

    // ════════════════════ resumeSearch ════════════════════

    @Override
    @Transactional(readOnly = true)
    public ApiResponse<List<HrRecEmployeeDto>> getResumeSearchList(HrRecSearchDto criteria) {
        log.info("getResumeSearchList - keyword={}, recType={}, finalConfirm={}, period={}", criteria.getKeyword(),
                criteria.getRecType(), criteria.getFinalConfirm(), criteria.getInterviewPeriod());
        try {
            if (StringUtils.hasText(criteria.getInterviewPeriod()) && !isValidDate(criteria.getInterviewPeriod())) {
                return ApiResponse.error(ERR_INVALID_DATE, ERR_INVALID_DATE);
            }
            List<HrRecEmployeeDto> list = mapper.selectResumeSearchList(criteria);
            log.info("getResumeSearchList - {} dòng", list.size());
            return ApiResponse.success(list);
        } catch (Exception e) {
            log.error("Lỗi tra cứu hồ sơ ứng viên: {}", e.getMessage(), e);
            return ApiResponse.error(ERR_SYSTEM, e.getMessage());
        }
    }

    // ════════════════════ Helpers ════════════════════

    /** Kiểm tra họ tên + định dạng ngày dd/MM/yyyy + số năm kinh nghiệm / điểm trung bình là số. */
    private String validateRecPage(HrRecEmployeeDto dto) {
        if (!StringUtils.hasText(dto.getEmpName())) {
            return ERR_NAME_REQUIRED;
        }
        for (String d : new String[] { dto.getEmpBirthday(), dto.getFinalGradDate(), dto.getIdcardStartDate(),
                dto.getInterviewPeriod() }) {
            if (StringUtils.hasText(d) && !isValidDate(d)) {
                return ERR_INVALID_DATE;
            }
        }
        for (String n : new String[] { dto.getWorkExperience(), dto.getAverageScore() }) {
            if (StringUtils.hasText(n) && !n.trim().matches("^\\d+(\\.\\d+)?$")) {
                return ERR_INVALID_NUMBER;
            }
        }
        return null;
    }

    private boolean isValidDate(String s) {
        try {
            LocalDate.parse(s.trim(), DMY);
            return true;
        } catch (Exception e) {
            return false;
        }
    }

    private String checkFile(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            return ERR_FILE_EMPTY;
        }
        if (file.getSize() > MAX_FILE_SIZE) {
            return ERR_FILE_TOO_LARGE;
        }
        String name = file.getOriginalFilename() == null ? "" : file.getOriginalFilename();
        int dot = name.lastIndexOf('.');
        String ext = dot >= 0 ? name.substring(dot).toLowerCase(Locale.ROOT) : "";
        return ALLOWED_EXT.contains(ext) ? null : ERR_FILE_TYPE;
    }

    /** Lưu file vào {upload}/recFiles/&lt;uuid&gt;.&lt;ext&gt; - trả về filePath (tương đối) + fileName gốc. */
    private Map<String, String> storeFile(MultipartFile file) throws Exception {
        Path dir = Paths.get(fileUploadPath, REC_DIR);
        if (!Files.exists(dir)) {
            Files.createDirectories(dir);
        }
        String raw = file.getOriginalFilename();
        String originalName = Paths.get(StringUtils.cleanPath(raw != null ? raw : "file")).getFileName().toString();
        int dot = originalName.lastIndexOf('.');
        String ext = dot >= 0 ? originalName.substring(dot).toLowerCase(Locale.ROOT) : "";
        String storedName = UUID.randomUUID() + ext;
        Files.copy(file.getInputStream(), dir.resolve(storedName), StandardCopyOption.REPLACE_EXISTING);
        log.info("storeFile - {} -> {}/{}", originalName, REC_DIR, storedName);
        Map<String, String> result = new HashMap<>();
        result.put("filePath", REC_DIR + "/" + storedName);
        result.put("fileName", originalName);
        return result;
    }
}
