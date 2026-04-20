import { Component, OnInit } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { CommonModule } from '@angular/common';

interface Producto {
  id: number;
  nombre: string;
  descripcion: string;
  precio: number;
}

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './app.component.html',
  styleUrls: ['./app.component.css']
})
export class AppComponent implements OnInit {
  productos: Producto[] = [];
  loading = true;
  error = '';

  // Reemplazar IP_PRIVADA_BACKEND con la IP privada real de EC2-2
  private apiUrl = 'http://172.31.16.114:8080/datos';

  constructor(private http: HttpClient) {}

  ngOnInit(): void {
    this.cargarDatos();
  }

  cargarDatos(): void {
    this.loading = true;
    this.error = '';
    this.http.get<Producto[]>(this.apiUrl).subscribe({
      next: (data) => {
        this.productos = data;
        this.loading = false;
      },
      error: (err) => {
        this.error = 'Error al conectar con el backend: ' + err.message;
        this.loading = false;
      }
    });
  }
}
