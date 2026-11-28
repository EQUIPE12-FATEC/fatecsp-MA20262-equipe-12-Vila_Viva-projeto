package com.vilaviva.model;

import jakarta.persistence.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "planilhas")
public class Planilha {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(nullable = false, length = 255)
    private String nome;
    @Column(nullable = false, length = 100)
    private String categoria;
    @Column(nullable = false, unique = true, length = 500)
    private String caminho;
    @Column(nullable = false)
    private Long tamanho;
    @Column(name = "data_upload", nullable = false)
    private LocalDateTime dataUpload;

    protected Planilha() {
    }

    public Planilha(String nome, String categoria, String caminho, long tamanho) {
        this.nome = nome;
        this.categoria = categoria;
        this.caminho = caminho;
        this.tamanho = tamanho;
        this.dataUpload = LocalDateTime.now();
    }

    public Long getId() {
        return id;
    }

    public String getNome() {
        return nome;
    }

    public String getCategoria() {
        return categoria;
    }

    public String getCaminho() {
        return caminho;
    }

    public Long getTamanho() {
        return tamanho;
    }

    public LocalDateTime getDataUpload() {
        return dataUpload;
    }
}
