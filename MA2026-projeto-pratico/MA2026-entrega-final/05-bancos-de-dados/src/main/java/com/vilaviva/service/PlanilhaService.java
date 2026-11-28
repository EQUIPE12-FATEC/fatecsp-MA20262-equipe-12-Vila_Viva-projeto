package com.vilaviva.service;

import com.vilaviva.model.Planilha;
import com.vilaviva.repository.PlanilhaRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.http.HttpStatus;

import java.nio.file.*;
import java.io.*;
import java.util.*;

@Service
public class PlanilhaService implements CommandLineRunner {

    private final PlanilhaRepository repo;
    private final Path pasta;

    public PlanilhaService(PlanilhaRepository repo, @Value("${app.storage}") String storage) {
        this.repo = repo;
        this.pasta = Path.of(storage).toAbsolutePath().normalize();
    }

    @Override
    public void run(String... args) throws IOException {
        Files.createDirectories(pasta);
        cadastrarOriginal("Vila_Viva_COVID19.xlsx", "COVID-19");
        cadastrarOriginal("Vila_Viva_Dengue.xlsx", "Dengue");
        cadastrarOriginal("Vila_Viva_Pneumonia.xlsx", "Pneumonia");
    }

    private void cadastrarOriginal(String nome, String categoria) throws IOException {
        Path arquivo = pasta.resolve(nome);
        String caminho = "storage/" + nome;
        if (Files.isRegularFile(arquivo) && repo.findByCaminho(caminho).isEmpty())
            repo.save(new Planilha(nome, categoria, caminho, Files.size(arquivo)));
    }

    public List<Planilha> listar() {
        return repo.findAll(org.springframework.data.domain.Sort.by("id"));
    }

    public Planilha buscar(Long id) {
        return repo.findById(id).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Planilha não encontrada"));
    }

    public Path arquivo(Planilha p) {
        String nome = Path.of(p.getCaminho()).getFileName().toString();
        Path f = pasta.resolve(nome).normalize();
        if (!f.startsWith(pasta) || !Files.isRegularFile(f, LinkOption.NOFOLLOW_LINKS))
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Arquivo não encontrado");
        return f;
    }

    public Planilha upload(MultipartFile file, String categoria) throws IOException {
        String nome = file.getOriginalFilename();
        categoria = categoria.trim();
        if (file.isEmpty() || nome == null || nome.length() > 255 || nome.contains("/") || nome.contains("\\") || !nome.toLowerCase(Locale.ROOT).endsWith(".xlsx") || categoria.isEmpty() || categoria.length() > 100)
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Informe um XLSX e uma categoria válida");
        String chave = UUID.randomUUID() + ".xlsx";
        Path destino = pasta.resolve(chave);
        try {
            try (InputStream in = file.getInputStream()) {
                Files.copy(in, destino);
            }
            try (java.util.zip.ZipFile zip = new java.util.zip.ZipFile(destino.toFile())) {
                if (zip.getEntry("xl/workbook.xml") == null)
                    throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "XLSX inválido");
            } catch (java.util.zip.ZipException e) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "XLSX inválido");
            }
            return repo.saveAndFlush(new Planilha(nome, categoria, "storage/" + chave, Files.size(destino)));
        } catch (IOException | RuntimeException e) {
            Files.deleteIfExists(destino);
            throw e;
        }
    }
}
