package com.vilaviva.repository;

import com.vilaviva.model.Planilha;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface PlanilhaRepository extends JpaRepository<Planilha, Long> {
    Optional<Planilha> findByCaminho(String caminho);
}
