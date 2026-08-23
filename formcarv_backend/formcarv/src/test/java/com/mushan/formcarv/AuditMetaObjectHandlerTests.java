package com.mushan.formcarv;

import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.TableField;
import com.mushan.formcarv.progress.entity.BodyMetric;
import com.mushan.formcarv.user.entity.AppUser;
import com.mushan.formcarv.workout.entity.Workout;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.transaction.annotation.Transactional;
import com.mushan.formcarv.user.mapper.AppUserMapper;

import java.lang.reflect.Field;
import java.time.LocalDateTime;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@Transactional
class AuditMetaObjectHandlerTests {

    @Autowired
    private AppUserMapper appUserMapper;

    @Test
    void auditFieldsDeclareMybatisPlusFillPolicies() throws Exception {
        assertFill(AppUser.class, "createdAt", FieldFill.INSERT);
        assertFill(AppUser.class, "updatedAt", FieldFill.INSERT_UPDATE);
        assertFill(Workout.class, "createdAt", FieldFill.INSERT);
        assertFill(BodyMetric.class, "createdAt", FieldFill.INSERT);
    }

    @Test
    void mapperFillsInsertAndUpdateTimesWithoutOverwritingExplicitInsertTime() throws Exception {
        AppUser user = new AppUser();
        user.setUsername("audit_" + UUID.randomUUID().toString().replace("-", "").substring(0, 10));
        user.setPasswordHash("hash");
        user.setDisplayName("audit");

        appUserMapper.insert(user);
        assertThat(user.getCreatedAt()).isNotNull();
        assertThat(user.getUpdatedAt()).isNotNull();
        AppUser persisted = appUserMapper.selectById(user.getId());
        LocalDateTime createdAt = persisted.getCreatedAt();
        LocalDateTime firstUpdatedAt = persisted.getUpdatedAt();

        Thread.sleep(5);
        persisted.setDisplayName("updated");
        persisted.setUpdatedAt(null);
        appUserMapper.updateById(persisted);
        AppUser updated = appUserMapper.selectById(user.getId());
        assertThat(updated.getCreatedAt()).isEqualTo(createdAt);
        assertThat(updated.getUpdatedAt()).isAfter(firstUpdatedAt);

        LocalDateTime explicitTime = LocalDateTime.of(2020, 1, 2, 3, 4);
        AppUser explicit = new AppUser();
        explicit.setUsername("audit_" + UUID.randomUUID().toString().replace("-", "").substring(0, 10));
        explicit.setPasswordHash("hash");
        explicit.setCreatedAt(explicitTime);
        explicit.setUpdatedAt(explicitTime);
        appUserMapper.insert(explicit);
        assertThat(explicit.getCreatedAt()).isEqualTo(explicitTime);
        assertThat(explicit.getUpdatedAt()).isEqualTo(explicitTime);
    }

    private void assertFill(Class<?> type, String fieldName, FieldFill expected) throws Exception {
        Field field = type.getDeclaredField(fieldName);
        TableField annotation = field.getAnnotation(TableField.class);
        assertThat(annotation)
                .as("%s.%s should use MyBatis-Plus auto-fill", type.getSimpleName(), fieldName)
                .isNotNull();
        assertThat(annotation.fill()).isEqualTo(expected);
    }
}
