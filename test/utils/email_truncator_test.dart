import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pos/utils/email_truncator.dart';

void main() {
  // Every character is 10 px wide, so the expected results can be counted by hand.
  double measure(String text) => text.length * 10.0;

  String fit(String email, double maxWidth) => truncateEmailToFit(email, maxWidth: maxWidth, measure: measure);

  const longEmail = 'averylong.emailthatissuperannoyinglylong@mercor.expert'; // 40 + 14 characters

  test('an email that fits is shown whole', () {
    expect(fit('john@doe.io', 110), 'john@doe.io');
  });

  test('a long email keeps the domain and cuts the middle of the part before @', () {
    // 35 characters fit: 14 for the domain and 3 for ***, so 18 of the part before @ stay, 12 at the start and 6 at the end.
    expect(fit(longEmail, 350), 'averylong.em***lylong@mercor.expert');
  });

  test('it keeps as many characters as fit', () {
    // 34 characters fit: 17 of the part before @ stay, 12 at the start and 5 at the end.
    expect(fit(longEmail, 349), 'averylong.em***ylong@mercor.expert');
  });

  test('the test account stays recognizable', () {
    expect(fit('khambalia.meitnerium.calcium@mercor.expert', 300), 'khambalia***cium@mercor.expert');
  });

  test('when even one character before @ does not fit, it returns the shortest form', () {
    expect(fit(longEmail, 100), 'a***@mercor.expert');
  });

  test('a short part before @ is left alone, because cutting it would not make it shorter', () {
    expect(fit('jo@averyveryverylongdomainname.example', 100), 'jo@averyveryverylongdomainname.example');
  });

  test('text without @ has its middle cut', () {
    expect(fit('averylongusernamewithoutdomain', 100), 'avery***in');
  });
}
