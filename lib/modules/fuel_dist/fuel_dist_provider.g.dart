// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fuel_dist_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$getCurrentFuelSessionHash() =>
    r'cd1638b7e9493c0ab6eeb430a314aa10bfd241eb';

/// See also [GetCurrentFuelSession].
@ProviderFor(GetCurrentFuelSession)
final getCurrentFuelSessionProvider =
    AutoDisposeAsyncNotifierProvider<
      GetCurrentFuelSession,
      FuelSessionModel?
    >.internal(
      GetCurrentFuelSession.new,
      name: r'getCurrentFuelSessionProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$getCurrentFuelSessionHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$GetCurrentFuelSession = AutoDisposeAsyncNotifier<FuelSessionModel?>;
String _$getFuelDriverListHash() => r'df9555fa872c7d6f4696e3c5ade59edc46eca233';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

abstract class _$GetFuelDriverList
    extends BuildlessAutoDisposeAsyncNotifier<List<PICModel>> {
  late final String searchName;

  FutureOr<List<PICModel>> build({required String searchName});
}

/// See also [GetFuelDriverList].
@ProviderFor(GetFuelDriverList)
const getFuelDriverListProvider = GetFuelDriverListFamily();

/// See also [GetFuelDriverList].
class GetFuelDriverListFamily extends Family<AsyncValue<List<PICModel>>> {
  /// See also [GetFuelDriverList].
  const GetFuelDriverListFamily();

  /// See also [GetFuelDriverList].
  GetFuelDriverListProvider call({required String searchName}) {
    return GetFuelDriverListProvider(searchName: searchName);
  }

  @override
  GetFuelDriverListProvider getProviderOverride(
    covariant GetFuelDriverListProvider provider,
  ) {
    return call(searchName: provider.searchName);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'getFuelDriverListProvider';
}

/// See also [GetFuelDriverList].
class GetFuelDriverListProvider
    extends
        AutoDisposeAsyncNotifierProviderImpl<
          GetFuelDriverList,
          List<PICModel>
        > {
  /// See also [GetFuelDriverList].
  GetFuelDriverListProvider({required String searchName})
    : this._internal(
        () => GetFuelDriverList()..searchName = searchName,
        from: getFuelDriverListProvider,
        name: r'getFuelDriverListProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$getFuelDriverListHash,
        dependencies: GetFuelDriverListFamily._dependencies,
        allTransitiveDependencies:
            GetFuelDriverListFamily._allTransitiveDependencies,
        searchName: searchName,
      );

  GetFuelDriverListProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.searchName,
  }) : super.internal();

  final String searchName;

  @override
  FutureOr<List<PICModel>> runNotifierBuild(
    covariant GetFuelDriverList notifier,
  ) {
    return notifier.build(searchName: searchName);
  }

  @override
  Override overrideWith(GetFuelDriverList Function() create) {
    return ProviderOverride(
      origin: this,
      override: GetFuelDriverListProvider._internal(
        () => create()..searchName = searchName,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        searchName: searchName,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<GetFuelDriverList, List<PICModel>>
  createElement() {
    return _GetFuelDriverListProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is GetFuelDriverListProvider && other.searchName == searchName;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, searchName.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin GetFuelDriverListRef
    on AutoDisposeAsyncNotifierProviderRef<List<PICModel>> {
  /// The parameter `searchName` of this provider.
  String get searchName;
}

class _GetFuelDriverListProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<
          GetFuelDriverList,
          List<PICModel>
        >
    with GetFuelDriverListRef {
  _GetFuelDriverListProviderElement(super.provider);

  @override
  String get searchName => (origin as GetFuelDriverListProvider).searchName;
}

String _$getFuelTruckHash() => r'cfdf46a984359970c6d247f1b68b0e432d8ae806';

/// See also [GetFuelTruck].
@ProviderFor(GetFuelTruck)
final getFuelTruckProvider =
    AutoDisposeAsyncNotifierProvider<
      GetFuelTruck,
      List<FuelTruckModel>
    >.internal(
      GetFuelTruck.new,
      name: r'getFuelTruckProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$getFuelTruckHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$GetFuelTruck = AutoDisposeAsyncNotifier<List<FuelTruckModel>>;
String _$createSessionHash() => r'9aadccbcf58802b2eba87416e70c514bda4d1633';

/// See also [CreateSession].
@ProviderFor(CreateSession)
final createSessionProvider =
    AutoDisposeAsyncNotifierProvider<CreateSession, void>.internal(
      CreateSession.new,
      name: r'createSessionProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$createSessionHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$CreateSession = AutoDisposeAsyncNotifier<void>;
String _$closeFuelSessionHash() => r'6dea74f8c4c94ca6828e032f5da06ca50225f457';

/// See also [CloseFuelSession].
@ProviderFor(CloseFuelSession)
final closeFuelSessionProvider =
    AutoDisposeAsyncNotifierProvider<CloseFuelSession, void>.internal(
      CloseFuelSession.new,
      name: r'closeFuelSessionProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$closeFuelSessionHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$CloseFuelSession = AutoDisposeAsyncNotifier<void>;
String _$fuelIssueHash() => r'c85b277f62609a6d1a3b53ab9dfac6b414aa9602';

/// See also [FuelIssue].
@ProviderFor(FuelIssue)
final fuelIssueProvider =
    AutoDisposeAsyncNotifierProvider<FuelIssue, void>.internal(
      FuelIssue.new,
      name: r'fuelIssueProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$fuelIssueHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$FuelIssue = AutoDisposeAsyncNotifier<void>;
String _$getUnitListBudgetHash() => r'96f3f0778f3d869b30352d398aceecfae6264a7a';

abstract class _$GetUnitListBudget
    extends BuildlessAutoDisposeAsyncNotifier<List<AssetModel>> {
  late final String session_id;

  FutureOr<List<AssetModel>> build({required String session_id});
}

/// See also [GetUnitListBudget].
@ProviderFor(GetUnitListBudget)
const getUnitListBudgetProvider = GetUnitListBudgetFamily();

/// See also [GetUnitListBudget].
class GetUnitListBudgetFamily extends Family<AsyncValue<List<AssetModel>>> {
  /// See also [GetUnitListBudget].
  const GetUnitListBudgetFamily();

  /// See also [GetUnitListBudget].
  GetUnitListBudgetProvider call({required String session_id}) {
    return GetUnitListBudgetProvider(session_id: session_id);
  }

  @override
  GetUnitListBudgetProvider getProviderOverride(
    covariant GetUnitListBudgetProvider provider,
  ) {
    return call(session_id: provider.session_id);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'getUnitListBudgetProvider';
}

/// See also [GetUnitListBudget].
class GetUnitListBudgetProvider
    extends
        AutoDisposeAsyncNotifierProviderImpl<
          GetUnitListBudget,
          List<AssetModel>
        > {
  /// See also [GetUnitListBudget].
  GetUnitListBudgetProvider({required String session_id})
    : this._internal(
        () => GetUnitListBudget()..session_id = session_id,
        from: getUnitListBudgetProvider,
        name: r'getUnitListBudgetProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$getUnitListBudgetHash,
        dependencies: GetUnitListBudgetFamily._dependencies,
        allTransitiveDependencies:
            GetUnitListBudgetFamily._allTransitiveDependencies,
        session_id: session_id,
      );

  GetUnitListBudgetProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.session_id,
  }) : super.internal();

  final String session_id;

  @override
  FutureOr<List<AssetModel>> runNotifierBuild(
    covariant GetUnitListBudget notifier,
  ) {
    return notifier.build(session_id: session_id);
  }

  @override
  Override overrideWith(GetUnitListBudget Function() create) {
    return ProviderOverride(
      origin: this,
      override: GetUnitListBudgetProvider._internal(
        () => create()..session_id = session_id,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        session_id: session_id,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<GetUnitListBudget, List<AssetModel>>
  createElement() {
    return _GetUnitListBudgetProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is GetUnitListBudgetProvider && other.session_id == session_id;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, session_id.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin GetUnitListBudgetRef
    on AutoDisposeAsyncNotifierProviderRef<List<AssetModel>> {
  /// The parameter `session_id` of this provider.
  String get session_id;
}

class _GetUnitListBudgetProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<
          GetUnitListBudget,
          List<AssetModel>
        >
    with GetUnitListBudgetRef {
  _GetUnitListBudgetProviderElement(super.provider);

  @override
  String get session_id => (origin as GetUnitListBudgetProvider).session_id;
}

String _$getCurrentBudgetHash() => r'7b6d771da8bb23e00ed599da0d5c673b9935d5c3';

/// See also [GetCurrentBudget].
@ProviderFor(GetCurrentBudget)
final getCurrentBudgetProvider =
    AutoDisposeAsyncNotifierProvider<
      GetCurrentBudget,
      FuelBudgetModel?
    >.internal(
      GetCurrentBudget.new,
      name: r'getCurrentBudgetProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$getCurrentBudgetHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$GetCurrentBudget = AutoDisposeAsyncNotifier<FuelBudgetModel?>;
String _$setFuelDistHash() => r'9a25db03c84c5d6efac65938db0af8ffa0399ae1';

/// See also [SetFuelDist].
@ProviderFor(SetFuelDist)
final setFuelDistProvider =
    AutoDisposeAsyncNotifierProvider<SetFuelDist, void>.internal(
      SetFuelDist.new,
      name: r'setFuelDistProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$setFuelDistHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$SetFuelDist = AutoDisposeAsyncNotifier<void>;
String _$getSubContHash() => r'0ab7ef297d6d8dc6399b536d96db7f44628db632';

/// See also [GetSubCont].
@ProviderFor(GetSubCont)
final getSubContProvider =
    AutoDisposeAsyncNotifierProvider<GetSubCont, List<SubContModel>>.internal(
      GetSubCont.new,
      name: r'getSubContProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$getSubContHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$GetSubCont = AutoDisposeAsyncNotifier<List<SubContModel>>;
String _$getSubContUnitHash() => r'986e4ae1aecd8f0e782f77ab52ca3eccf7d16b4a';

/// See also [GetSubContUnit].
@ProviderFor(GetSubContUnit)
final getSubContUnitProvider =
    AutoDisposeAsyncNotifierProvider<
      GetSubContUnit,
      List<SubContUnitModel>
    >.internal(
      GetSubContUnit.new,
      name: r'getSubContUnitProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$getSubContUnitHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$GetSubContUnit = AutoDisposeAsyncNotifier<List<SubContUnitModel>>;
String _$historyFuelSessionHash() =>
    r'fdbc47f076b5954daa946563a65dd9b6d1ba2ce3';

/// See also [HistoryFuelSession].
@ProviderFor(HistoryFuelSession)
final historyFuelSessionProvider =
    AutoDisposeAsyncNotifierProvider<
      HistoryFuelSession,
      List<FuelSessionModel>
    >.internal(
      HistoryFuelSession.new,
      name: r'historyFuelSessionProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$historyFuelSessionHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$HistoryFuelSession = AutoDisposeAsyncNotifier<List<FuelSessionModel>>;
String _$getDetailFuelSessionHash() =>
    r'515f57c28fb839480f2dd0df2e22f362594bf1ac';

abstract class _$GetDetailFuelSession
    extends BuildlessAutoDisposeAsyncNotifier<FuelSessionModel> {
  late final String id;

  FutureOr<FuelSessionModel> build({required String id});
}

/// See also [GetDetailFuelSession].
@ProviderFor(GetDetailFuelSession)
const getDetailFuelSessionProvider = GetDetailFuelSessionFamily();

/// See also [GetDetailFuelSession].
class GetDetailFuelSessionFamily extends Family<AsyncValue<FuelSessionModel>> {
  /// See also [GetDetailFuelSession].
  const GetDetailFuelSessionFamily();

  /// See also [GetDetailFuelSession].
  GetDetailFuelSessionProvider call({required String id}) {
    return GetDetailFuelSessionProvider(id: id);
  }

  @override
  GetDetailFuelSessionProvider getProviderOverride(
    covariant GetDetailFuelSessionProvider provider,
  ) {
    return call(id: provider.id);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'getDetailFuelSessionProvider';
}

/// See also [GetDetailFuelSession].
class GetDetailFuelSessionProvider
    extends
        AutoDisposeAsyncNotifierProviderImpl<
          GetDetailFuelSession,
          FuelSessionModel
        > {
  /// See also [GetDetailFuelSession].
  GetDetailFuelSessionProvider({required String id})
    : this._internal(
        () => GetDetailFuelSession()..id = id,
        from: getDetailFuelSessionProvider,
        name: r'getDetailFuelSessionProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$getDetailFuelSessionHash,
        dependencies: GetDetailFuelSessionFamily._dependencies,
        allTransitiveDependencies:
            GetDetailFuelSessionFamily._allTransitiveDependencies,
        id: id,
      );

  GetDetailFuelSessionProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.id,
  }) : super.internal();

  final String id;

  @override
  FutureOr<FuelSessionModel> runNotifierBuild(
    covariant GetDetailFuelSession notifier,
  ) {
    return notifier.build(id: id);
  }

  @override
  Override overrideWith(GetDetailFuelSession Function() create) {
    return ProviderOverride(
      origin: this,
      override: GetDetailFuelSessionProvider._internal(
        () => create()..id = id,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        id: id,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<
    GetDetailFuelSession,
    FuelSessionModel
  >
  createElement() {
    return _GetDetailFuelSessionProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is GetDetailFuelSessionProvider && other.id == id;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, id.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin GetDetailFuelSessionRef
    on AutoDisposeAsyncNotifierProviderRef<FuelSessionModel> {
  /// The parameter `id` of this provider.
  String get id;
}

class _GetDetailFuelSessionProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<
          GetDetailFuelSession,
          FuelSessionModel
        >
    with GetDetailFuelSessionRef {
  _GetDetailFuelSessionProviderElement(super.provider);

  @override
  String get id => (origin as GetDetailFuelSessionProvider).id;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
