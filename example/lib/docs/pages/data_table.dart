import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/data_table/data_table_payments.dart';
import 'package:example/docs/examples/data_table/data_table_remote.dart';

final dataTableDoc = ComponentDoc(
  slug: 'data_table',
  title: 'Data Table',
  description:
      'Rows and columns with sorting, filtering, selection and paging, '
      'all held by a `UnaDataTableController`; made with '
      '`UnaDataTableController.remote`, it asks a server for one page at a '
      'time instead. For cells of your own with none of that, use '
      '`UnaTable`, the grid it is built on.',
  examples: [
    ComponentExample(
      id: 'data_table_payments',
      title: 'Payments',
      description:
          'A column with a `compare` sorts. Tap its header to sort, again '
          'to reverse and a third time to clear. `selectable: true` adds '
          'the check boxes, and the controller\'s `pageSize` pages the '
          'rows.',
      minPreviewHeight: 420,
      builder: (_) => const DataTablePaymentsExample(),
    ),
    ComponentExample(
      id: 'data_table_remote',
      title: 'Rows from a server',
      description:
          '`UnaDataTableController.remote` holds one page and asks a source '
          'for each. `onPageRequested` gets the page, the sort and the '
          '`query`, and answers with a `UnaDataTablePage` of rows and, '
          'optionally, the `rowCount`. Skeleton rows stand in while a page '
          'loads, and an answer overtaken by a newer request is dropped. '
          'The table sorts and filters nothing itself. A column is '
          'sortable with `sortable: true`, and the source does the rest.',
      minPreviewHeight: 520,
      builder: (_) => const DataTableRemoteExample(),
    ),
  ],
);
