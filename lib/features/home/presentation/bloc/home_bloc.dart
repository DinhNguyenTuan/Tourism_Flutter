import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/home_data_model.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc() : super(const HomeInitial()) {
    on<HomeDataRequested>(_onDataRequested);
    on<HomeRefreshRequested>(_onRefreshRequested);
  }

  Future<void> _onDataRequested(
    HomeDataRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(const HomeLoading());
    await Future.delayed(const Duration(milliseconds: 500));
    emit(_mockHomeData());
  }

  Future<void> _onRefreshRequested(
    HomeRefreshRequested event,
    Emitter<HomeState> emit,
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));
    emit(_mockHomeData());
  }

  HomeLoaded _mockHomeData() {
    return HomeLoaded(
      data: HomeDataModel(
        title: 'Khám phá Đà Nẵng',
        subtitle: 'Cập nhật những địa điểm mới nhất',
        items: [
          const HomeItemModel(
            id: '1',
            name: 'Cầu Rồng Đà Nẵng',
            description: 'Biểu tượng của thành phố',
          ),
          const HomeItemModel(
            id: '2',
            name: 'Bán đảo Sơn Trà',
            description: 'Thiên đường thiên nhiên',
          ),
          const HomeItemModel(
            id: '3',
            name: 'Ngũ Hành Sơn',
            description: 'Danh lam thắng cảnh',
          ),
          const HomeItemModel(
            id: '4',
            name: 'Phố cổ Hội An',
            description: 'Di sản văn hóa thế giới',
          ),
          const HomeItemModel(
            id: '5',
            name: 'Bãi Biển Mỹ Khê',
            description: 'Bãi biển đẹp nhất Châu Á',
          ),
          const HomeItemModel(
            id: '6',
            name: 'Sun World Ba Na Hills',
            description: 'Khu du lịch nổi tiếng',
          ),
          const HomeItemModel(
            id: '7',
            name: 'Chùa Linh Ứng',
            description: 'Ngôi chùa lớn nhất Đà Nẵng',
          ),
          const HomeItemModel(
            id: '8',
            name: 'Công Viên APEC',
            description: 'Công viên quốc tế',
          ),
        ],
      ),
    );
  }
}