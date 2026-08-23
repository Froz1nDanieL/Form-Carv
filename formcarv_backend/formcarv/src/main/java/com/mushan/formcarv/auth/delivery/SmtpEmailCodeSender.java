package com.mushan.formcarv.auth.delivery;

import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
@ConditionalOnProperty(prefix = "formcarv.email", name = "enabled", havingValue = "true")
public class SmtpEmailCodeSender implements EmailCodeSender {
    private final JavaMailSender mailSender;

    @Value("${formcarv.email.from}")
    private String from;

    @Override
    public void send(String email, String code) {
        SimpleMailMessage message = new SimpleMailMessage();
        message.setFrom(from);
        message.setTo(email);
        message.setSubject("FormCarv 验证码");
        message.setText("你的验证码是 " + code + "，10 分钟内有效。");
        mailSender.send(message);
    }
}
