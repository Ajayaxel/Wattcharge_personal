import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wattcharge/core/api/api_client.dart';
import 'package:wattcharge/features/profile/data/models/address_model.dart';
import 'package:wattcharge/features/profile/data/repositories/location_repository.dart';

// ==========================================
// Location Events
// ==========================================
abstract class LocationEvent {}

class FetchLocations extends LocationEvent {}

class AddLocation extends LocationEvent {
  final AddressItem location;
  AddLocation(this.location);
}

class DeleteLocation extends LocationEvent {
  final String id;
  DeleteLocation(this.id);
}

// ==========================================
// Location States
// ==========================================
abstract class LocationState {}

class LocationInitial extends LocationState {}

class LocationLoading extends LocationState {}

class LocationsLoaded extends LocationState {
  final List<AddressItem> locations;
  LocationsLoaded(this.locations);
}

class LocationOperationSuccess extends LocationState {
  final String message;
  LocationOperationSuccess(this.message);
}

class LocationFailure extends LocationState {
  final String error;
  LocationFailure(this.error);
}

// ==========================================
// Location BLoC
// ==========================================
class LocationBloc extends Bloc<LocationEvent, LocationState> {
  final LocationRepository _locationRepository;
  List<AddressItem> _currentLocations = [];

  LocationBloc(this._locationRepository) : super(LocationInitial()) {
    on<FetchLocations>(_onFetchLocations);
    on<AddLocation>(_onAddLocation);
    on<DeleteLocation>(_onDeleteLocation);
  }

  Future<void> _onFetchLocations(FetchLocations event, Emitter<LocationState> emit) async {
    emit(LocationLoading());
    try {
      final locations = await _locationRepository.getLocations();
      _currentLocations = List.from(locations);
      emit(LocationsLoaded(locations));
    } on ApiException catch (e) {
      emit(LocationFailure(e.message));
    } catch (e) {
      emit(LocationFailure('Failed to load locations. Please try again.'));
    }
  }

  Future<void> _onAddLocation(AddLocation event, Emitter<LocationState> emit) async {
    emit(LocationLoading());
    try {
      final newLocation = await _locationRepository.addLocation(event.location);
      _currentLocations.insert(0, newLocation);
      emit(LocationOperationSuccess('Address saved successfully.'));
      emit(LocationsLoaded(List.from(_currentLocations)));
    } on ApiException catch (e) {
      emit(LocationFailure(e.message));
      emit(LocationsLoaded(List.from(_currentLocations)));
    } catch (e) {
      emit(LocationFailure('Failed to save address. Please try again.'));
      emit(LocationsLoaded(List.from(_currentLocations)));
    }
  }

  Future<void> _onDeleteLocation(DeleteLocation event, Emitter<LocationState> emit) async {
    emit(LocationLoading());
    try {
      await _locationRepository.deleteLocation(event.id);
      _currentLocations.removeWhere((item) => item.id == event.id);
      emit(LocationOperationSuccess('Address deleted successfully.'));
      emit(LocationsLoaded(List.from(_currentLocations)));
    } on ApiException catch (e) {
      emit(LocationFailure(e.message));
      emit(LocationsLoaded(List.from(_currentLocations)));
    } catch (e) {
      emit(LocationFailure('Failed to delete address. Please try again.'));
      emit(LocationsLoaded(List.from(_currentLocations)));
    }
  }
}
