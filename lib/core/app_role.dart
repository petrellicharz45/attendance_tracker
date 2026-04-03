enum AppRole { stockController, teamLead, admin, superAdmin }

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
