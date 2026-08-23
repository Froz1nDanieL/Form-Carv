package com.mushan.formcarv.auth.verification;

import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("account_verification_code")
public class AccountVerificationCode {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long userId;
    private String channel;
    private String purpose;
    private String destination;
    private String codeHash;
    private Integer failedAttempts;
    private LocalDateTime expiresAt;
    private LocalDateTime consumedAt;
    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createdAt;
}
