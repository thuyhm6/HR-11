package com.ait.hrm.empinfo.service.impl;

import com.ait.ess.empinfo.dto.EssFileDto;
import com.ait.ess.empinfo.mapper.EssFileMapper;
import com.ait.hrm.empinfo.dto.PersonalInfoEditDto;
import com.ait.hrm.empinfo.mapper.HrPersonalInfoEditMapper;
import com.ait.hrm.empinfo.model.HrSpecialMatter;
import com.ait.hrm.empinfo.service.HrPersonalInfoAccess;
import com.ait.hrm.empinfo.service.HrPersonalInfoEditService;
import com.ait.hrm.empinfo.service.HrSpecialMatterService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.NoSuchElementException;
import java.util.Set;
import java.util.UUID;

@Service
public class HrPersonalInfoEditServiceImpl implements HrPersonalInfoEditService {

    private static final Logger log = LoggerFactory.getLogger(HrPersonalInfoEditServiceImpl.class);

    /** Loại bản ghi -> ESS_FILE.APPLY_TYPE (giữ nguyên mã của bản gốc để đọc được file cũ). */
    private static final Map<String, String> APPLY_TYPES = Map.of(
            TYPE_LANGUAGE, "hrLanguageLevel",
            TYPE_SPECIAL, "hrSpecialMatter",
            TYPE_DOCUMENT, "hrPassportPerson");

    private static final long MAX_FILE_SIZE = 20L * 1024L * 1024L;
    /** API tải file mở trực tiếp trên trình duyệt (inline) nên không nhận html/svg/script. */
    private static final Set<String> ALLOWED_EXTENSIONS = Set.of("pdf", "doc", "docx", "xls", "xlsx", "ppt", "pptx",
            "jpg", "jpeg", "png", "gif", "bmp", "tif", "tiff", "txt", "csv", "zip", "rar", "7z", "hwp", "msg", "eml");

    @Value("${app.file.upload.path:D:/source/VHR/HTSV_HR/resources/fileUpload}")
    private String fileUploadPath;

    @Autowired
    private HrPersonalInfoEditMapper mapper;

    @Autowired
    private HrSpecialMatterService specialMatterService;

    @Autowired
    private EssFileMapper essFileMapper;

    @Autowired
    private HrPersonalInfoAccess access;

    // ==================== Thông tin cơ bản / cá nhân ====================

    @Override
    @Transactional(readOnly = true)
    public PersonalInfoEditDto.Basic getBasic(String personId) {
        checkEmployee(personId);
        return mapper.selectBasic(personId);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void saveBasic(PersonalInfoEditDto.Basic basic) {
        checkEmployee(basic.getPersonId());
        log.info("Cập nhật thông tin cơ bản personId={}", basic.getPersonId());
        try {
            mapper.updateBasic(basic);
        } catch (RuntimeException e) {
            log.error("Lỗi cập nhật thông tin cơ bản personId={}: {}", basic.getPersonId(), e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(readOnly = true)
    public PersonalInfoEditDto.Profile getProfile(String personId) {
        checkEmployee(personId);
        return mapper.selectProfile(personId);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void saveProfile(PersonalInfoEditDto.Profile profile) {
        checkEmployee(profile.getPersonId());
        if (!StringUtils.hasText(profile.getLocalName())) {
            throw new IllegalArgumentException("Họ tên không được để trống");
        }
        log.info("Cập nhật thông tin cá nhân personId={}", profile.getPersonId());
        try {
            mapper.updateEmployeeName(profile);
            mapper.insertProfileIfMissing(profile.getPersonId());
            mapper.updateProfile(profile);
        } catch (RuntimeException e) {
            log.error("Lỗi cập nhật thông tin cá nhân personId={}: {}", profile.getPersonId(), e.getMessage(), e);
            throw e;
        }
    }

    // ==================== Ngoại ngữ / Hạng mục đặc biệt / Bằng cấp ====================

    @Override
    @Transactional(readOnly = true)
    public List<?> getRecords(String type, String personId) {
        applyType(type);
        checkEmployee(personId);
        return switch (type) {
            case TYPE_LANGUAGE -> mapper.selectLanguageList(personId);
            case TYPE_SPECIAL -> specialMatterService.getByPersonId(personId);
            default -> mapper.selectDocumentList(personId);
        };
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public String saveLanguage(PersonalInfoEditDto.Language language) {
        checkEmployee(language.getPersonId());
        if (!StringUtils.hasText(language.getLanguageType())) {
            throw new IllegalArgumentException("Ngôn ngữ không được để trống");
        }
        log.info("Lưu trình độ ngoại ngữ personId={}, no={}", language.getPersonId(), language.getLanguageNo());
        try {
            if (StringUtils.hasText(language.getLanguageNo())) {
                requireFound(mapper.updateLanguage(language));
            } else {
                language.setLanguageNo(mapper.selectNextLanguageNo());
                mapper.insertLanguage(language);
            }
            return language.getLanguageNo();
        } catch (RuntimeException e) {
            log.error("Lỗi lưu trình độ ngoại ngữ personId={}: {}", language.getPersonId(), e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public String saveSpecial(HrSpecialMatter matter) {
        checkEmployee(matter.getPersonId());
        matter.setOtFlag(null); // form ở trang này không có ô Tăng ca -> thêm mới = mặc định 1, sửa = giữ nguyên
        if (StringUtils.hasText(matter.getSpecialNo())) {
            requireFound(specialMatterService.updateSpecialMatter(matter) ? 1 : 0);
            return matter.getSpecialNo();
        }
        return specialMatterService.insertSpecialMatter(matter);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public String saveDocument(PersonalInfoEditDto.Document document) {
        checkEmployee(document.getPersonId());
        log.info("Lưu thông tin bằng cấp personId={}, no={}", document.getPersonId(), document.getPassperNo());
        try {
            if (StringUtils.hasText(document.getPassperNo())) {
                requireFound(mapper.updateDocument(document));
            } else {
                document.setPassperNo(mapper.selectNextPassperNo());
                mapper.insertDocument(document);
            }
            return document.getPassperNo();
        } catch (RuntimeException e) {
            log.error("Lỗi lưu thông tin bằng cấp personId={}: {}", document.getPersonId(), e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int deleteRecords(String type, String personId, List<String> recordNos) {
        applyType(type);
        checkEmployee(personId);
        if (recordNos == null || recordNos.isEmpty()) {
            throw new IllegalArgumentException("Chưa chọn dữ liệu cần xóa");
        }
        log.info("Xóa bản ghi type={}, personId={}, nos={}", type, personId, recordNos);
        try {
            return switch (type) {
                case TYPE_LANGUAGE -> mapper.deleteLanguages(personId, recordNos);
                case TYPE_SPECIAL -> specialMatterService.deleteSpecialMatters(personId, recordNos);
                default -> mapper.deleteDocuments(personId, recordNos);
            };
        } catch (RuntimeException e) {
            log.error("Lỗi xóa bản ghi type={}, personId={}: {}", type, personId, e.getMessage(), e);
            throw e;
        }
    }

    // ==================== File đính kèm (ESS_FILE) ====================

    @Override
    @Transactional(readOnly = true)
    public List<EssFileDto> getFiles(String type, String personId, String recordNo) {
        checkRecord(type, personId, recordNo);
        return essFileMapper.selectFilesByApply(applyType(type), recordNo);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int uploadFiles(String type, String personId, String recordNo, List<MultipartFile> files) {
        checkRecord(type, personId, recordNo);
        for (MultipartFile file : files) {
            String ext = StringUtils.getFilenameExtension(file.getOriginalFilename());
            if (file.isEmpty() || file.getSize() > MAX_FILE_SIZE || ext == null
                    || !ALLOWED_EXTENSIONS.contains(ext.toLowerCase(Locale.ROOT))) {
                throw new IllegalArgumentException("File rỗng, vượt quá 20MB hoặc sai định dạng: "
                        + file.getOriginalFilename());
            }
        }
        log.info("Upload file type={}, recordNo={}, files={}", type, recordNo, files.size());
        try {
            Path dir = Paths.get(fileUploadPath);
            Files.createDirectories(dir);
            for (MultipartFile file : files) {
                String originalName = StringUtils.getFilename(StringUtils.cleanPath(file.getOriginalFilename()));
                String storedName = UUID.randomUUID() + "." + StringUtils.getFilenameExtension(originalName);
                try (InputStream in = file.getInputStream()) {
                    Files.copy(in, dir.resolve(storedName));
                }
                EssFileDto dto = new EssFileDto();
                dto.setApplyType(applyType(type));
                dto.setApplyNo(recordNo);
                dto.setFileUrl(storedName);
                dto.setFileName(originalName);
                essFileMapper.insertEssFile(dto);
            }
            return files.size();
        } catch (IOException e) {
            log.error("Lỗi ghi file type={}, recordNo={}: {}", type, recordNo, e.getMessage(), e);
            throw new UncheckedIOException(e);
        } catch (RuntimeException e) {
            log.error("Lỗi lưu file type={}, recordNo={}: {}", type, recordNo, e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int deleteFiles(String type, String personId, String recordNo, List<String> fileNos) {
        checkRecord(type, personId, recordNo);
        if (fileNos == null || fileNos.isEmpty()) {
            return 0; // EssFileMapper.deactivateFiles coi danh sách rỗng là "xóa tất cả"
        }
        log.info("Xóa file type={}, recordNo={}, fileNos={}", type, recordNo, fileNos);
        try {
            return essFileMapper.deactivateFiles(applyType(type), recordNo, fileNos);
        } catch (RuntimeException e) {
            log.error("Lỗi xóa file type={}, recordNo={}: {}", type, recordNo, e.getMessage(), e);
            throw e;
        }
    }

    // ==================== Kiểm tra ====================

    private void checkEmployee(String personId) {
        if (!StringUtils.hasText(personId)) {
            throw new IllegalArgumentException("Thiếu personId");
        }
        access.requireEdit(personId);
        requireFound(mapper.countEmployee(personId));
    }

    private void checkRecord(String type, String personId, String recordNo) {
        applyType(type);
        checkEmployee(personId);
        requireFound(mapper.countRecord(type, personId, recordNo));
    }

    private static String applyType(String type) {
        String applyType = type == null ? null : APPLY_TYPES.get(type);
        if (applyType == null) {
            throw new IllegalArgumentException("Loại dữ liệu không hợp lệ: " + type);
        }
        return applyType;
    }

    private static void requireFound(int count) {
        if (count == 0) {
            throw new NoSuchElementException("Không tìm thấy dữ liệu");
        }
    }
}
