package com.mushan.formcarv.auth.delivery;

public interface SmsCodeSender {
    void send(String phoneE164, String code);
}
