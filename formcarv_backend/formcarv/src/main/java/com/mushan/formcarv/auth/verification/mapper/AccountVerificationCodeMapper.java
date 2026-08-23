package com.mushan.formcarv.auth.verification.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.mushan.formcarv.auth.verification.AccountVerificationCode;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Update;

import java.time.LocalDateTime;

public interface AccountVerificationCodeMapper extends BaseMapper<AccountVerificationCode> {
    @Update("""
            UPDATE account_verification_code
            SET consumed_at = #{consumedAt}
            WHERE id = #{id}
              AND consumed_at IS NULL
              AND expires_at > #{consumedAt}
              AND failed_attempts < #{maxAttempts}
            """)
    int consumeIfAvailable(@Param("id") Long id,
                           @Param("consumedAt") LocalDateTime consumedAt,
                           @Param("maxAttempts") int maxAttempts);

    @Update("""
            UPDATE account_verification_code
            SET failed_attempts = failed_attempts + 1
            WHERE id = #{id}
              AND consumed_at IS NULL
              AND failed_attempts < #{maxAttempts}
            """)
    int incrementFailedAttempts(@Param("id") Long id,
                                @Param("maxAttempts") int maxAttempts);
}
