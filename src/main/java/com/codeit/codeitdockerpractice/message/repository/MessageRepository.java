package com.codeit.codeitdockerpractice.message.repository;

import com.codeit.codeitdockerpractice.message.entiry.Message;
import org.springframework.data.jpa.repository.JpaRepository;

public interface MessageRepository extends JpaRepository<Message, Long> {
}
