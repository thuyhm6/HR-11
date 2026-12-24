package com.ait.hrm.empinfo.mapper;

import com.ait.hrm.empinfo.dto.PersonalInfoEditDto;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/** Các chức năng "Cập nhật" của trang /view-personal-info. cpnyId / lang / adminID / adminIP tự inject. */
@Mapper
public interface HrPersonalInfoEditMapper {

    /** Nhân viên có thuộc công ty hiện tại không (0/1). */
    int countEmployee(@Param("personId") String personId);

    PersonalInfoEditDto.Basic selectBasic(@Param("personId") String personId);

    int updateBasic(PersonalInfoEditDto.Basic basic);

    PersonalInfoEditDto.Profile selectProfile(@Param("personId") String personId);

    int updateEmployeeName(PersonalInfoEditDto.Profile profile);

    /** Tạo dòng HR_PERSONAL_INFO rỗng nếu nhân viên chưa có, để updateProfile luôn có dòng để ghi. */
    int insertProfileIfMissing(@Param("personId") String personId);

    int updateProfile(PersonalInfoEditDto.Profile profile);

    List<PersonalInfoEditDto.Language> selectLanguageList(@Param("personId") String personId);

    String selectNextLanguageNo();

    int insertLanguage(PersonalInfoEditDto.Language language);

    int updateLanguage(PersonalInfoEditDto.Language language);

    int deleteLanguages(@Param("personId") String personId, @Param("nos") List<String> nos);

    List<PersonalInfoEditDto.Document> selectDocumentList(@Param("personId") String personId);

    String selectNextPassperNo();

    int insertDocument(PersonalInfoEditDto.Document document);

    int updateDocument(PersonalInfoEditDto.Document document);

    int deleteDocuments(@Param("personId") String personId, @Param("nos") List<String> nos);

    /** Bản ghi recordNo có thuộc nhân viên personId không - type: language | special | document. */
    int countRecord(@Param("type") String type, @Param("personId") String personId, @Param("recordNo") String recordNo);
}
