const express = require('express');
const cors = require('cors');
const morgan = require('morgan');
const fs = require('fs');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 3000;
const DB_FILE = path.join(__dirname, 'database.json');

app.use(cors());
app.use(express.json());
app.use(morgan('dev'));

// Cargar películas desde base de datos JSON
const readDatabase = () => {
  try {
    if (!fs.existsSync(DB_FILE)) {
      // Base de datos por defecto
      const defaultData = [
        {
          id: '1',
          title: 'Inception',
          director: 'Christopher Nolan',
          year: 2010,
          rating: 4.8,
          review: 'Una obra maestra de la ciencia ficción y la mente.',
          watched: true,
          posterUrl: 'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=500&auto=format&fit=crop&q=60'
        },
        {
          id: '2',
          title: 'Interstellar',
          director: 'Christopher Nolan',
          year: 2014,
          rating: 4.9,
          review: 'Visualmente hermosa y emocionalmente devastadora.',
          watched: false,
          posterUrl: 'https://images.unsplash.com/photo-1451187580459-43490279c0fa?w=500&auto=format&fit=crop&q=60'
        }
      ];
      fs.writeFileSync(DB_FILE, JSON.stringify(defaultData, null, 2));
      return defaultData;
    }
    const data = fs.readFileSync(DB_FILE, 'utf8');
    return JSON.parse(data);
  } catch (error) {
    console.error('Error leyendo base de datos:', error);
    return [];
  }
};

// Guardar películas en base de datos JSON
const writeDatabase = (data) => {
  try {
    fs.writeFileSync(DB_FILE, JSON.stringify(data, null, 2));
  } catch (error) {
    console.error('Error escribiendo base de datos:', error);
  }
};

// --- ENDPOINTS API ---

// 1. Obtener todas las películas
app.get('/api/movies', (req, res) => {
  const movies = readDatabase();
  res.json(movies);
});

// 2. Obtener una película por ID
app.get('/api/movies/:id', (req, res) => {
  const movies = readDatabase();
  const movie = movies.find(m => m.id === req.params.id);
  if (!movie) {
    return res.status(404).json({ error: 'Película no encontrada' });
  }
  res.json(movie);
});

// 3. Crear una nueva película
app.post('/api/movies', (req, res) => {
  const { title, director, year, rating, review, watched, posterUrl } = req.body;
  
  if (!title || !director || !year) {
    return res.status(400).json({ error: 'Título, director y año son requeridos' });
  }

  const movies = readDatabase();
  const newMovie = {
    id: Date.now().toString(), // Generación de ID simple
    title,
    director,
    year: parseInt(year),
    rating: parseFloat(rating) || 0.0,
    review: review || '',
    watched: !!watched,
    posterUrl: posterUrl || 'https://images.unsplash.com/photo-1594909122845-11baa439b7bf?w=500&auto=format&fit=crop&q=60'
  };

  movies.push(newMovie);
  writeDatabase(movies);

  res.status(201).json(newMovie);
});

// 4. Actualizar una película
app.put('/api/movies/:id', (req, res) => {
  const movies = readDatabase();
  const movieIndex = movies.findIndex(m => m.id === req.params.id);

  if (movieIndex === -1) {
    return res.status(404).json({ error: 'Película no encontrada' });
  }

  const { title, director, year, rating, review, watched, posterUrl } = req.body;
  const currentMovie = movies[movieIndex];

  const updatedMovie = {
    ...currentMovie,
    title: title !== undefined ? title : currentMovie.title,
    director: director !== undefined ? director : currentMovie.director,
    year: year !== undefined ? parseInt(year) : currentMovie.year,
    rating: rating !== undefined ? parseFloat(rating) : currentMovie.rating,
    review: review !== undefined ? review : currentMovie.review,
    watched: watched !== undefined ? !!watched : currentMovie.watched,
    posterUrl: posterUrl !== undefined ? posterUrl : currentMovie.posterUrl
  };

  movies[movieIndex] = updatedMovie;
  writeDatabase(movies);

  res.json(updatedMovie);
});

// 5. Eliminar una película
app.delete('/api/movies/:id', (req, res) => {
  const movies = readDatabase();
  const filteredMovies = movies.filter(m => m.id !== req.params.id);

  if (movies.length === filteredMovies.length) {
    return res.status(404).json({ error: 'Película no encontrada' });
  }

  writeDatabase(filteredMovies);
  res.json({ message: 'Película eliminada correctamente' });
});

// Iniciar servidor en 0.0.0.0 para acceso desde emuladores y red local
app.listen(PORT, '0.0.0.0', () => {
  console.log(`Servidor API ejecutándose en http://localhost:${PORT}`);
  console.log(`Acceso desde Android Emulator: http://10.0.2.2:${PORT}`);
});
