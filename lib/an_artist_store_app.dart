import 'dart:async';

import 'package:anartiststore/backdrop/backdrop.dart';
import 'package:anartiststore/bloc/products_bloc.dart';
import 'package:anartiststore/cart/expanding_bottom_sheet.dart';
import 'package:anartiststore/data/remote/currency_service.dart';
import 'package:anartiststore/data/remote/models/logging_interceptor.dart';
import 'package:anartiststore/data/remote/retrofit_client/currency_rest_client.dart';
import 'package:anartiststore/data/remote/retrofit_client/retrofit_rest_client.dart';
import 'package:anartiststore/data/repositories/contact_repository_impl.dart';
import 'package:anartiststore/data/repositories/email_repository_impl.dart';
import 'package:anartiststore/data/repositories/products_repository_impl.dart';
import 'package:anartiststore/data/repositories/shared_preferences_cart_repository.dart';
import 'package:anartiststore/data/repositories/shared_preferences_currency_repository.dart';
import 'package:anartiststore/data/repositories/shared_preferences_favourites_repository.dart';
import 'package:anartiststore/enums/group.dart';
import 'package:anartiststore/group/group_menu_page.dart';
import 'package:anartiststore/home_page.dart';
import 'package:anartiststore/login.dart';
import 'package:anartiststore/model/app_state_model.dart';
import 'package:anartiststore/model/cart_repository.dart';
import 'package:anartiststore/model/contact_repository.dart';
import 'package:anartiststore/model/currency_repository.dart';
import 'package:anartiststore/model/email_repository.dart';
import 'package:anartiststore/model/favourites_repository.dart';
import 'package:anartiststore/model/product.dart';
import 'package:anartiststore/model/products_repository.dart';
import 'package:anartiststore/page_status.dart';
import 'package:anartiststore/product_details_page.dart';
import 'package:anartiststore/res/resources.dart';
import 'package:anartiststore/res/values/constants.dart' as constants;
import 'package:anartiststore/router/app_route.dart';
import 'package:anartiststore/scrim.dart';
import 'package:anartiststore/services/home_widget_service.dart';
import 'package:anartiststore/settings/about_us_page.dart';
import 'package:anartiststore/settings/contact_page.dart';
import 'package:anartiststore/settings/cookie_policy_page.dart';
import 'package:anartiststore/settings/privacy_policy_page.dart';
import 'package:anartiststore/settings/terms_of_use_page.dart';
import 'package:anartiststore/supplemental/layout_cache.dart';
import 'package:anartiststore/supplemental/product_grid_view.dart';
import 'package:anartiststore/theme.dart';
import 'package:anartiststore/ui/app_error_widget.dart';
import 'package:anartiststore/ui/empty_favourites.dart';
import 'package:anartiststore/ui/skeleton_product_grid_view.dart';
import 'package:app_links/app_links.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_translate/flutter_translate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scoped_model/scoped_model.dart';

import 'data/app_options.dart';

class AnArtistStoreApp extends StatefulWidget {
  const AnArtistStoreApp({super.key});

  @override
  State<AnArtistStoreApp> createState() => _AnArtistStoreAppState();
}

class _AnArtistStoreAppState extends State<AnArtistStoreApp>
    with TickerProviderStateMixin, RestorationMixin {
  final Map<String, List<List<int>>> _layouts = <String, List<List<int>>>{};
  final _RestorableAppStateModel _model = _RestorableAppStateModel();
  final RestorableDouble _expandingTabIndex = RestorableDouble(0);
  final RestorableDouble _tabIndex = RestorableDouble(1);
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  late AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;
  StreamSubscription<Uri?>? _widgetClickSubscription;

  /// [AnimationController] to coordinate both the opening/closing of backdrop
  /// and sliding of expanding bottom sheet.
  late AnimationController _controller;

  /// [AnimationController] for expanding/collapsing the cart menu.
  late AnimationController _expandingController;

  @override
  String get restorationId => 'an_artist_store_app_state';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_model, 'app_state_model');
    registerForRestoration(_tabIndex, 'tab_index');
    final RestorableDouble expandingTabIndex = RestorableDouble(0);
    registerForRestoration(expandingTabIndex, 'expanding_tab_index');
    _controller.value = _tabIndex.value;
    _expandingController.value = expandingTabIndex.value;

    _model.value.removeListener(_onModelUpdated);
    _model.value.addListener(_onModelUpdated);
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
      value: 1,
    );
    // Save state restoration animation values only when the cart page
    // fully opens or closes.
    _controller.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) {
        _tabIndex.value = _controller.value;
      }
    });
    _expandingController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _initDeepLinks();
  }

  void _onModelUpdated() {
    if (_model.isRegistered) {
      final BuildContext? context = _navigatorKey.currentContext;
      if (context != null) {
        final ProductsState state = context.read<ProductsBloc>().state;
        _syncHomeWidget(_model.value, state);
      }
    }
  }

  void _syncHomeWidget(AppStateModel model, ProductsState state) {
    HomeWidgetService.updateWidgetData(
      cartCount: model.totalCartQuantity,
      favouritesCount: state.favouriteIds.length,
      storeName: "Anna's Store",
      featuredProduct: state.products.firstOrNull,
    );
  }

  void _initDeepLinks() async {
    await HomeWidgetService.initialize();

    _appLinks = AppLinks();

    final Uri? initialUri = await _appLinks.getInitialLink();
    if (initialUri != null) {
      _handleDeepLink(initialUri);
    } else {
      final Uri? initialWidgetUri =
          await HomeWidgetService.getInitiallyLaunchedUri();
      if (initialWidgetUri != null) {
        _handleDeepLink(initialWidgetUri);
      }
    }

    _linkSubscription = _appLinks.uriLinkStream.listen((Uri uri) {
      _handleDeepLink(uri);
    });

    _widgetClickSubscription = HomeWidgetService.listenToWidgetClicks((
      Uri? uri,
    ) {
      if (uri != null) {
        _handleDeepLink(uri);
      }
    });
  }

  void _handleDeepLink(Uri uri) {
    debugPrint('Received deep link: $uri');
    final String scheme = uri.scheme;
    final String host = uri.host;
    final String path = uri.path;

    if (scheme == 'anartiststore' || host == constants.domain) {
      final String action = path.isNotEmpty ? path.replaceAll('/', '') : host;
      if (action == 'cart') {
        _expandingController.forward();
      } else if (action == 'favourites') {
        _navigatorKey.currentState?.popUntil(
          (Route<Object?> route) => route.isFirst,
        );
        final BuildContext? currentContext = _navigatorKey.currentContext;
        if (currentContext != null) {
          currentContext.read<ProductsBloc>().add(
            const ShowGroupEvent(Group.favourites),
          );
        }
      } else if (action == 'contact') {
        _navigatorKey.currentState?.pushNamed(AppRoute.contact.path);
      } else if (action == 'products') {
        _navigatorKey.currentState?.popUntil(
          (Route<Object?> route) => route.isFirst,
        );
        final BuildContext? currentContext = _navigatorKey.currentContext;
        if (currentContext != null) {
          currentContext.read<ProductsBloc>().add(
            const ShowGroupEvent(Group.all),
          );
        }
      } else if (action == 'search') {
        _navigatorKey.currentState?.popUntil(
          (Route<Object?> route) => route.isFirst,
        );
        final BuildContext? currentContext = _navigatorKey.currentContext;
        if (currentContext != null) {
          currentContext.read<ProductsBloc>().add(
            const ShowGroupEvent(Group.all),
          );
        }
      } else if (uri.pathSegments.length == 2 &&
          uri.pathSegments.firstOrNull == constants.productsPath) {
        final String productId = uri.pathSegments.lastOrNull ?? '';
        _navigateToProductDetails(productId);
      }
    }
  }

  void _navigateToProductDetails(String productId) {
    if (_model.isRegistered) {
      final Product? product = _model.value.getProductById(productId);
      if (product != null) {
        _navigatorKey.currentState?.pushNamed(
          AppRoute.productDetails.path,
          arguments: product,
        );
      } else {
        debugPrint('Product not found for deep link: $productId');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    LocalizationProvider.of(context);
    return ScopedModel<AppStateModel>(
      model: _model.value,
      child: BlocProvider<ProductsBloc>(
        create: (BuildContext _) =>
            ProductsBloc(_productRepository, _favouritesRepository)
              ..add(const LoadProductsEvent())
              ..add(const LoadFavouritesEvent()),
        child: PageStatus(
          menuController: _controller,
          cartController: _expandingController,
          child: PopScope<Object?>(
            onPopInvokedWithResult: _onWillPop,
            child: MaterialApp(
              navigatorKey: _navigatorKey,
              debugShowCheckedModeBanner: false,
              title: Resources.of(context).strings.title,
              localizationsDelegates: <LocalizationsDelegate<Object?>>[
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
                LocalizedApp.of(context).delegate,
              ],
              supportedLocales: LocalizedApp.of(
                context,
              ).delegate.supportedLocales,
              locale: LocalizedApp.of(context).delegate.currentLocale,
              initialRoute: AppRoute.home.path,
              builder: (BuildContext context, Widget? child) {
                return Stack(
                  children: <Widget>[
                    ?child,
                    ExcludeSemantics(
                      child: Scrim(controller: _expandingController),
                    ),
                    Align(
                      alignment: AlignmentDirectional.bottomEnd,
                      child: Semantics(
                        container: true,
                        sortKey: const OrdinalSortKey(0, name: 'home'),
                        child: ExpandingBottomSheet(
                          hideController: _controller,
                          expandingController: _expandingController,
                        ),
                      ),
                    ),
                  ],
                );
              },
              routes: <String, WidgetBuilder>{
                AppRoute.login.path: (BuildContext context) =>
                    const LoginPage(),
                AppRoute.aboutUs.path: (BuildContext _) {
                  return const AboutUsPage();
                },
                AppRoute.contact.path: (BuildContext _) {
                  return const ContactPage();
                },
                AppRoute.termsOfUse.path: (BuildContext _) {
                  return const TermsOfUsePage();
                },
                AppRoute.privacyPolicy.path: (BuildContext _) {
                  return const PrivacyPolicyPage();
                },
                AppRoute.cookiePolicy.path: (BuildContext _) {
                  return const CookiePolicyPage();
                },
                AppRoute.productDetails.path: (BuildContext context) {
                  final ModalRoute<Object?>? route = ModalRoute.of(context);
                  if (route != null) {
                    final Object? arguments = route.settings.arguments;
                    if (arguments is Product) {
                      return ProductDetailsPage(product: arguments);
                    }
                  }
                  return Scaffold(
                    body: Center(child: Text(translate('productNotFound'))),
                  );
                },
                AppRoute.home.path: (BuildContext _) =>
                    BlocBuilder<ProductsBloc, ProductsState>(
                      builder: (BuildContext context, ProductsState state) {
                        Widget frontLayer;
                        if (state is ErrorState) {
                          void retry() {
                            context.read<ProductsBloc>().add(
                              const LoadProductsEvent(),
                            );
                          }

                          if (state.products.isNotEmpty) {
                            frontLayer = Column(
                              children: <Widget>[
                                SizedBox(
                                  height: 140,
                                  child: AppErrorWidget(
                                    errorMessage: translate(
                                      'productCatalogLoadFailed',
                                    ),
                                    onRetry: retry,
                                  ),
                                ),
                                Expanded(
                                  child: ProductGridView(
                                    products: state.products,
                                    preloadProducts: state.products,
                                  ),
                                ),
                              ],
                            );
                          } else {
                            frontLayer = AppErrorWidget(
                              errorMessage: translate(
                                'productCatalogLoadFailed',
                              ),
                              onRetry: retry,
                            );
                          }
                        } else if (state.isLoading && state.products.isEmpty) {
                          frontLayer = const SkeletonProductGridView();
                        } else if (state is FilteredProductsState) {
                          if (state.group.isFavourites &&
                              state.filteredProducts.isEmpty) {
                            frontLayer = const EmptyFavourites();
                          } else {
                            frontLayer = ProductGridView(
                              products: state.filteredProducts,
                              preloadProducts: state.products,
                            );
                          }
                        } else {
                          frontLayer = ProductGridView(
                            products: state.products,
                            preloadProducts: state.products,
                          );
                        }

                        final Backdrop backdrop = Backdrop(
                          currentCategory: state.group,
                          frontLayer: frontLayer,
                          backLayer: GroupMenuPage(
                            currentCategory: state.group,
                            onCategoryTap: (Group group) => context
                                .read<ProductsBloc>()
                                .add(ShowGroupEvent(group)),
                          ),
                          frontTitle: Text(
                            Resources.of(context).strings.title,
                            style: TextStyle(
                              fontSize: Theme.of(
                                context,
                              ).textTheme.titleMedium?.fontSize,
                            ),
                          ),
                          backTitle: Text(translate('menu')),
                          products: state is FilteredProductsState
                              ? state.filteredProducts
                              : state.products,
                        );
                        _syncHomeWidget(_model.value, state);
                        return LayoutCache(
                          layouts: _layouts,
                          child: HomePage(backdrop: backdrop),
                        );
                      },
                    ),
              },
              theme: kAnArtistStoreTheme,
              darkTheme: kAnArtistStoreDarkTheme,
              themeMode: AppOptions.of(context).themeMode,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    if (_model.isRegistered) {
      _model.value.removeListener(_onModelUpdated);
    }
    _linkSubscription?.cancel();
    _widgetClickSubscription?.cancel();
    _controller.dispose();
    _expandingController.dispose();
    _tabIndex.dispose();
    _expandingTabIndex.dispose();
    super.dispose();
  }

  /// Closes the bottom sheet if it is open.
  Future<bool> _onWillPop(bool _, Object? _) async {
    final AnimationStatus status = _expandingController.status;
    if (status == AnimationStatus.completed ||
        status == AnimationStatus.forward) {
      await _expandingController.reverse();
      return false;
    }

    return true;
  }
}

ProductsRepository get _productRepository {
  return ProductsRepositoryImpl(
    RetrofitRestClient(Dio()..interceptors.add(const LoggingInterceptor())),
  );
}

FavouritesRepository get _favouritesRepository {
  return SharedPreferencesFavouritesRepository();
}

EmailRepository get _emailRepository {
  return EmailRepositoryImpl(
    RetrofitRestClient(Dio()..interceptors.add(const LoggingInterceptor())),
  );
}

ContactRepository get _contactRepository {
  return ContactRepositoryImpl(
    RetrofitRestClient(Dio()..interceptors.add(const LoggingInterceptor())),
  );
}

CurrencyRepository get _currencyRepository {
  return SharedPreferencesCurrencyRepository();
}

CartRepository get _cartRepository {
  return SharedPreferencesCartRepository();
}

CurrencyService get _currencyService {
  return CurrencyService(
    CurrencyRestClient(Dio()..interceptors.add(const LoggingInterceptor())),
  );
}

class _RestorableAppStateModel extends RestorableListenable<AppStateModel> {
  @override
  bool get isRegistered => super.isRegistered;

  @override
  AppStateModel createDefaultValue() =>
      AppStateModel(
          _productRepository,
          _emailRepository,
          _contactRepository,
          _currencyRepository,
          _currencyService,
          _cartRepository,
        )
        ..loadProducts()
        ..loadCurrency()
        ..loadCart();

  @override
  AppStateModel fromPrimitives(Object? data) {
    final AppStateModel appState =
        AppStateModel(
            _productRepository,
            _emailRepository,
            _contactRepository,
            _currencyRepository,
            _currencyService,
            _cartRepository,
          )
          ..loadProducts()
          ..loadCurrency()
          ..loadCart();

    if (data is Map<Object?, Object?>) {
      final Map<String, Object?> appData = Map<String, Object?>.from(data);

      // Reset selected category.
      final Object? categoryIndex = appData['category_index'];
      if (categoryIndex is int) {
        if (categoryIndex >= 0 && categoryIndex < Group.values.length) {
          appState.setCategory(Group.values[categoryIndex]);
        }
      }

      // Reset cart items.
      final Object? cartData = appData['cart_data'];
      if (cartData is Map<Object?, Object?>) {
        final Map<Object?, Object?> cartItems = cartData;
        cartItems.forEach((Object? id, Object? quantity) {
          if (id is String && quantity is int) {
            appState.addMultipleProductsToCart(id, quantity);
          }
        });
      }
    }

    return appState;
  }

  @override
  Object toPrimitives() {
    return <String, Object?>{
      'cart_data': value.productsInCart,
      'category_index': Group.values.indexOf(value.selectedCategory),
    };
  }
}
