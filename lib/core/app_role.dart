enum AppRole { stockController, teamLead, admin, superAdmin }

String roleKey(AppRole r) {
  switch (r) {
    case AppRole.stockController:
      return 'stockController';
    case AppRole.teamLead:
      return 'teamLead';
    case AppRole.admin:
      return 'admin';
    case AppRole.superAdmin:
      return 'superAdmin';
  }
}

AppRole parseRole(String? value) {
  switch (value) {
    case 'stockController':
      return AppRole.stockController;
    case 'teamLead':
      return AppRole.teamLead;
    case 'admin':
      return AppRole.admin;
    case 'superAdmin':
      return AppRole.superAdmin;
    default:
      return AppRole.stockController;
  }
}

String roleLabel(AppRole r) {
  switch (r) {
    case AppRole.stockController:
      return 'Stock Controller';
    case AppRole.teamLead:
      return 'TL';
    case AppRole.admin:
      return 'Admin';
    case AppRole.superAdmin:
      return 'Super Admin';
  }
}
