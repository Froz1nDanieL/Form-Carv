package com.mushan.formcarv.config;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.context.annotation.Configuration;

@Configuration
@MapperScan("com.mushan.formcarv.**.mapper")
public class MybatisPlusConfig {
}
