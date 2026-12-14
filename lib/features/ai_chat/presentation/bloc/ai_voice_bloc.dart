import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/storage/speaker_choice_store.dart';
import 'package:bravynix_school_erp/core/voice/speech_recognizer.dart';
import 'package:bravynix_school_erp/core/voice/speech_synthesizer.dart';
import 'package:equatable/equatable.dart';

sealed class AiVoiceEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// The screen opens: the phone's memory of the speaker is read.
final class AiVoiceStarted extends AiVoiceEvent {
  const new();
}

/// The mic is a switch (PRD 7.15): one tap starts listening and one tap stops it.
final class AiVoiceMicToggled extends AiVoiceEvent {
  const new();
}

/// The speaker button turns the spoken answers off and on; the phone remembers the choice.
final class AiVoiceSpeakerToggled extends AiVoiceEvent {
  const new();
}

/// An answer is whole: it is read aloud when the voice is on.
final class AiVoiceAnswered extends AiVoiceEvent {
  const new(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

/// A new question goes out: the reading of the answer before it is cut short.
final class AiVoiceQuestionSent extends AiVoiceEvent {
  const new();
}

class AiVoiceState extends Equatable {
  const new({this.speakerOn = true, this.listening = false, this.heard = '', this.problem});

  final bool speakerOn;
  final bool listening;

  /// The words heard in the last listening, which go into the message box as they come.
  final String heard;

  /// Why the last try to listen did not work; cleared when the mic is tapped again.
  final VoiceInputProblem? problem;

  AiVoiceState _with({bool? speakerOn, bool? listening, String? heard, VoiceInputProblem? problem}) => AiVoiceState(
    speakerOn: speakerOn ?? this.speakerOn,
    listening: listening ?? this.listening,
    heard: heard ?? this.heard,
    problem: problem,
  );

  @override
  List<Object?> get props => [speakerOn, listening, heard, problem];
}

/// The voice of Chat Buddy: the mic that turns the person's speech into the text of a question, and the speaker that
/// reads the answers aloud. Listening and speaking never go on together, so the mic does not hear the answer.
class AiVoiceBloc extends Bloc<AiVoiceEvent, AiVoiceState> {
  new(this._recognizer, this._synthesizer, this._choice) : super(const AiVoiceState()) {
    on<AiVoiceStarted>(_onStarted);
    on<AiVoiceMicToggled>(_onMic);
    on<AiVoiceSpeakerToggled>(_onSpeaker);
    on<AiVoiceAnswered>(_onAnswered);
    on<AiVoiceQuestionSent>((event, emit) => _synthesizer.stop());
  }

  final SpeechRecognizer _recognizer;
  final SpeechSynthesizer _synthesizer;
  final SpeakerChoiceStore _choice;

  /// The person tapped the mic again before listening had begun.
  bool _stopAsked = false;

  Future<void> _onStarted(AiVoiceStarted event, Emitter<AiVoiceState> emit) async {
    emit(state._with(speakerOn: await _choice.read(), problem: state.problem));
  }

  Future<void> _onMic(AiVoiceMicToggled event, Emitter<AiVoiceState> emit) async {
    if (state.listening) {
      _stopAsked = true;
      await _recognizer.stop();
      return;
    }
    _stopAsked = false;
    emit(state._with(listening: true, heard: ''));
    await _synthesizer.stop();
    if (_stopAsked) {
      emit(state._with(listening: false));
      return;
    }
    await emit.forEach<SpeechHeard>(
      _recognizer.listen(),
      onData: (speech) => state._with(listening: true, heard: speech.text),
      onError: (error, _) => state._with(
        listening: false,
        problem: error is VoiceInputException ? error.problem : VoiceInputProblem.unavailable,
      ),
    );
    if (!emit.isDone) emit(state._with(listening: false, problem: state.problem));
  }

  Future<void> _onSpeaker(AiVoiceSpeakerToggled event, Emitter<AiVoiceState> emit) async {
    final on = !state.speakerOn;
    emit(state._with(speakerOn: on, problem: state.problem));
    await _choice.write(on: on);
    if (!on) await _synthesizer.stop();
  }

  Future<void> _onAnswered(AiVoiceAnswered event, Emitter<AiVoiceState> emit) async {
    if (!state.speakerOn || state.listening) return;
    await _synthesizer.speak(event.text);
  }

  @override
  Future<void> close() async {
    // Leaving the screen ends the listening and the reading.
    await _recognizer.stop();
    await _synthesizer.stop();
    await super.close();
  }
}
