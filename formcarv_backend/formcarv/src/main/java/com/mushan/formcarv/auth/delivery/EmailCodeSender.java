package com.mushan.formcarv.auth.delivery;

public interface EmailCodeSender {
    void send(String email, String code);
}
