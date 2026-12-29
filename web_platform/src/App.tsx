import React from 'react';
import { HashRouter, Navigate, Route, Routes } from 'react-router-dom';
import { AppShell } from './components/AppShell';
import { AppProvider } from './context/AppContext';
import { AiTutorPage } from './pages/AiTutorPage';
import { ClassroomPage } from './pages/ClassroomPage';
import { GamesHubPage } from './pages/GamesHubPage';
import { ProfilePage } from './pages/ProfilePage';
import { RoadmapPage } from './pages/RoadmapPage';
import { VocabularyPage } from './pages/VocabularyPage';
import { FlashcardsGamePage } from './pages/games/FlashcardsGamePage';
import { GrammarDrillsPage } from './pages/games/GrammarDrillsPage';
import { MatchPairsGamePage } from './pages/games/MatchPairsGamePage';
import { MistakeVaultPage } from './pages/games/MistakeVaultPage';
import { ReadingPracticePage } from './pages/games/ReadingPracticePage';
import { SentenceBuilderPage } from './pages/games/SentenceBuilderPage';
import { SpeedQuizGamePage } from './pages/games/SpeedQuizGamePage';
import { WordScrambleGamePage } from './pages/games/WordScrambleGamePage';

export const App: React.FC = () => {
  return (
    <AppProvider>
      <HashRouter>
        <Routes>
          <Route element={<AppShell />}>
            <Route path="/" element={<RoadmapPage />} />
            <Route path="/classroom/:topicId" element={<ClassroomPage />} />
            <Route path="/games" element={<GamesHubPage />} />
            <Route path="/games/mistakes" element={<MistakeVaultPage />} />
            <Route
              path="/games/sentence-builder"
              element={<SentenceBuilderPage />}
            />
            <Route
              path="/games/grammar-drills"
              element={<GrammarDrillsPage />}
            />
            <Route path="/games/reading" element={<ReadingPracticePage />} />
            <Route path="/games/flashcards" element={<FlashcardsGamePage />} />
            <Route path="/games/match-pairs" element={<MatchPairsGamePage />} />
            <Route path="/games/speed-quiz" element={<SpeedQuizGamePage />} />
            <Route
              path="/games/word-scramble"
              element={<WordScrambleGamePage />}
            />
            <Route path="/tutor" element={<AiTutorPage />} />
            <Route path="/vocabulary" element={<VocabularyPage />} />
            <Route path="/profile" element={<ProfilePage />} />
            <Route path="*" element={<Navigate to="/" replace />} />
          </Route>
        </Routes>
      </HashRouter>
    </AppProvider>
  );
};

export default App;
