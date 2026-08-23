package com.mushan.formcarv;

import org.junit.jupiter.api.Test;
import java.nio.file.Files;
import java.nio.file.Path;

import static org.assertj.core.api.Assertions.assertThat;

class MailConfigurationTests {

    @Test
    void developmentConfigEnablesNetEaseSslSmtpWithDirectCredentials() throws Exception {
        String yaml = Files.readString(Path.of("src/main/resources/application.yml"));
        String mail = yaml.substring(yaml.indexOf("  mail:"), yaml.indexOf("formcarv:"));
        String formcarv = yaml.substring(yaml.indexOf("formcarv:"));

        assertThat(mail)
                .contains("host: smtp.163.com")
                .contains("port: 465")
                .containsPattern("(?m)^    username: .+@163\\.com$")
                .containsPattern("(?m)^    password: (?!\\$\\{).+$")
                .contains("ssl:\n            enable: true")
                .doesNotContain("${SMTP_");
        assertThat(formcarv)
                .contains("email:\n    enabled: true")
                .containsPattern("(?m)^    from: .+@163\\.com$");
    }
}
