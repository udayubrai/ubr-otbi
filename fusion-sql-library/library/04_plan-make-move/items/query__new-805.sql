-- ============================================================
-- REPORT  : Query (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_VERSIONS_B, EGP_COMPONENTS_B, EGP_ITEM_CLASSES_TL, EGP_ITEM_REVISIONS_B, EGP_REFERENCE_DESIGNATORS, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_TL, INV_ORG_PARAMETERS
-- PARAMS  : :P_ITEM1, :P_ITEM2, :P_LEVEL, :P_QTY0, :P_REV1, :P_REV2, :P_SORT
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 805.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH VersionDetails AS
  (
    SELECT
      /* MATERIALIZE */
      eirb.effectivity_date     effectivity_date
    , eirb.end_effectivity_date end_effectivity_date
    , eirb.inventory_item_id    inventory_item_id
    , eirb.revision             revision
    , eirb.revision_id          revision_id
    , evb.version_id            VersionID
    , (
        SELECT
          MAX(esib_2.version_start_date)
        FROM
          egp_system_items_b esib_2
        WHERE
          TRUNC(esib_2.version_start_date)    <= TRUNC(eirb.effectivity_date)
          AND esib_2.inventory_item_id         = eirb.inventory_item_id
          AND esib_2.inventory_organization_id = eirb.organization_id
        -- and esib_2.inventory_organization_id = esib_2.master_org_id
        -- and acd_type in ('PROD' ,'HISTORY')
        FETCH FIRST 1 rows only
      )
      LatestStartDate
    , (
        SELECT
          esib_3.version_id
        FROM
          egp_system_items_b esib_3
        WHERE
          version_start_date =
          (
            SELECT
              esib_4.version_start_date
            FROM
              egp_system_items_b esib_4
            WHERE
              TRUNC(esib_4.version_start_date)    <= TRUNC(eirb.effectivity_date)
              AND esib_4.inventory_item_id         = eirb.inventory_item_id
              AND esib_4.inventory_organization_id = eirb.organization_id
            -- and esib_4.inventory_organization_id = esib_4.master_org_id
            -- and acd_type in ('PROD' ,'HISTORY')
            FETCH FIRST 1 rows only
          )
          AND esib_3.inventory_item_id         = eirb.inventory_item_id
          AND esib_3.inventory_organization_id = eirb.organization_id
          AND esib_3.version_id                > -1
        -- and esib_3.inventory_organization_id = esib_3.master_org_id
        -- and acd_type in ('PROD' ,'HISTORY')
        FETCH FIRST 1 rows only
      )
      LatestVersionID
    FROM
      egp_item_revisions_b eirb
    , ego_versions_b       evb
    WHERE
      eirb.revision_id IN (:P_Rev1
                         , :P_Rev2)
      AND evb.pk3_value(+)     = eirb.revision_id
      AND eirb.organization_id =
      (
        SELECT
          organization_id
        FROM
          inv_org_parameters
        WHERE
          organization_id = master_organization_id
        FETCH FIRST 1 rows only
      )
  )
  -- select * from VersionDetails
, BOMRev1
  (
    PARENT_ITEM
  , ParentItemDesc
  , ParentItemID
  , Revision
  , BLevel
  , CHILD_ITEM
  , COMPINVID
  , COMPORGID
  , CHILD_DESC
  , ParentFullSequence
  , FullSequence
  , ComponentParentSequence
  , IC
  , CLCO
  , CHILD_QUANTITY
  , EffectiveQuantity
  , ChildSequence
  , RDListOrder
  , RefDes
  , SortSequence
  , LineID
  , EFFDate
  , Disable_Date
  , ItemVersionStart
  , ItemVersionEnd
  , SEQUENCE_NUM
  , BOMID
  )
  AS
  (
    SELECT
      ''   PARENT_ITEM
    , ''   ParentItemDesc
    , NULL ParentItemID
    , (
        SELECT
          eirb_i.revision
        FROM
          VersionDetails eirb_i
        WHERE
          eirb_i.revision_id = :P_Rev1
        FETCH FIRST 1 rows only
      )
                                     Revision
    , 0                              BLevel
    , ESI2.ITEM_Number               CHILD_ITEM
    , esi2.inventory_item_id         COMPINVID
    , ESI2.inventory_organization_id COMPORGID
    , (
        SELECT
          ESIvl.DESCRIPTION
        FROM
          egp_system_items_tl esivl
        WHERE
          1                                  = 1
          AND esi2.inventory_organization_id = esivl.organization_id
          AND esi2.inventory_item_id         = esivl.inventory_item_id
          AND esivl.language                 = 'US'
        FETCH FIRST 1 rows only
      )
                                 CHILD_DESC
    , ''                         ParentFullSequence
    , '0-0/'                     FullSequence
    , 0                          ComponentParentSequence
    , ESI2.item_catalog_group_id IC
    , eictl.item_class_name      CLCO
    , 1                          CHILD_QUANTITY
    , 1                          EffectiveQuantity
    , 0                          ChildSequence
    , 1                          RDListOrder
    , '---'                      RefDes
    , TO_CHAR(1, '0009')         SortSequence
    , TO_CHAR(1, '0009')         LineID
    , esi2.version_start_date    EFFDate
    , esi2.version_end_date      Disable_Date
    , (
        SELECT
          effectivity_date
        FROM
          VersionDetails
        WHERE
          revision_id = :P_Rev1
        FETCH FIRST 1 rows only
      )
      ItemVersionStart
    , (
        SELECT
          end_effectivity_date
        FROM
          VersionDetails
        WHERE
          revision_id = :P_Rev1
        FETCH FIRST 1 rows only
      )
                    ItemVersionEnd
    , 0             SEQUENCE_NUM
    , esi2.acd_type BOMID
    FROM
      EGP_SYSTEM_ITEMS_b  ESI2
    , egp_item_classes_TL eictl
    WHERE
      1                                  = 1
      AND ESI2.inventory_organization_id =
      (
        SELECT
          organization_id
        FROM
          inv_org_parameters
        WHERE
          organization_id = master_organization_id
        FETCH FIRST 1 rows only
      )
      AND ESI2.ITEM_NUMBER        = :P_Item1
      AND esi2.version_start_date =
      (
        SELECT
          LatestStartDate
        FROM
          VersionDetails
        WHERE
          revision_id= :P_Rev1
        FETCH FIRST 1 rows only
      )
      AND esi2.acd_type IN ('PROD'
                          , 'HISTORY')
      AND eictl.item_class_id(+) = esi2.item_catalog_group_id
      AND
      (
        eictl.language          = 'US'
        OR eictl.language IS NULL
      )
    UNION ALL
    SELECT
      /*+ FULL PARALLEL */
      BOMs.CHILD_ITEM PARENT_ITEM
    , BOMS.CHILD_DESC ParentItemDesc
    , BOMS.Compinvid  ParentItemID
    ,
      (
        CASE
          WHEN
            (
              SELECT
                VerDet.end_effectivity_date
              FROM
                VersionDetails VerDet
              WHERE
                VerDet.revision_id = :P_Rev1
              FETCH FIRST 1 rows only
            )
            IS NOT NULL
            THEN
            (
              SELECT
                eirb_i.revision
              FROM
                egp_item_revisions_b eirb_i
              WHERE
                eirb_i.inventory_item_id    = esi2.inventory_item_id
                AND eirb_i.organization_id  = esi2.inventory_organization_id
                AND eirb_i.effectivity_date <
                (
                  SELECT
                    COALESCE(VerDet.end_effectivity_date,SYSDATE)
                  FROM
                    VersionDetails VerDet
                  WHERE
                    VerDet.revision_id = :P_Rev1
                  FETCH FIRST 1 rows only
                )
                AND COALESCE(eirb_i.end_effectivity_date,SYSDATE) >=
                (
                  SELECT
                    COALESCE(VerDet.end_effectivity_date,SYSDATE)
                  FROM
                    VersionDetails VerDet
                  WHERE
                    VerDet.revision_id = :P_Rev1
                  FETCH FIRST 1 rows only
                )
              FETCH FIRST 1 rows only
            )
            ELSE
                 (
                   SELECT
                     eirb_i.revision
                   FROM
                     egp_item_revisions_b eirb_i
                   WHERE
                     eirb_i.inventory_item_id   = esi2.inventory_item_id
                     AND eirb_i.organization_id = esi2.organization_id
                     AND TRUNC(SYSDATE) BETWEEN TRUNC(eirb_i.EFFECTIVITY_DATE) AND TRUNC(NVL(eirb_i.END_EFFECTIVITY_DATE-1,SYSDATE+1))
                     AND eirb_i.implementation_date IS NOT NULL
                   FETCH FIRST 1 rows only
            )
        END
      )
                                     Revision
    , BOMs.BLevel + 1                BLevel
    , esi2.ITEM_Number               CHILD_ITEM
    , esi2.inventory_item_id         COMPINVID
    , ESI2.inventory_ORGANIZATION_ID COMPORGID
    , (
        SELECT
          ESIvl.DESCRIPTION
        FROM
          egp_system_items_tl esivl
        WHERE
          1                                  = 1
          AND esi2.inventory_organization_id = esivl.organization_id
          AND esi2.inventory_item_id         = esivl.inventory_item_id
          AND esivl.language                 = 'US'
        FETCH FIRST 1 rows only
      )
                        CHILD_DESC
    , BOMs.FullSequence ParentFullSequence
    , BOMs.FullSequence       ||
        TO_CHAR(BOMs.BLevel)  ||
      '-'                     ||
        TO_CHAR(ECB.ITEM_NUM) ||
      '/'                                             FullSequence
    , BOMs.ChildSequence                              ComponentParentSequence
    , ESI2.item_catalog_group_id                      IC
    , eictl.item_class_name                           CLCO
    , ECB.COMPONENT_QUANTITY                          CHILD_QUANTITY
    , ECB.COMPONENT_QUANTITY * BOMs.EffectiveQuantity EffectiveQuantity
    , ECB.COMPONENT_SEQUENCE_ID                       ChildSequence
    , Row_Number() over (PARTITION BY ECB.component_sequence_id ORDER BY
                         erd.component_reference_designator) RDListOrder
    , COALESCE(erd.component_reference_designator, '---')    RefDes
    ,
       -- BOMs.SortSequence || to_char(BOMs.BLevel + 1, '009') || to_char(ECB.ITEM_NUM, '0009')
      -- SortSequence,
       -- BOMs.SortSequence || to_char(BOMs.BLevel + 1, '009') || to_char(ECB.ITEM_NUM, '0009')
      -- LineID,
       CASE :P_Sort
        WHEN 'Sequence'
          THEN (BOMs.SortSequence           ||
            TO_CHAR(BOMs.BLevel + 1, '009') ||
            TO_CHAR(ECB.ITEM_NUM, '0009'))
        WHEN 'Rank'
          THEN (BOMs.SortSequence           ||
            TO_CHAR(BOMs.BLevel + 1, '009') ||
            TO_CHAR(dense_rank() over (PARTITION BY BOMS.SortSequence ORDER BY
                                       ECB.Item_num), '0009'))
          ELSE (BOMs.SortSequence           ||
            TO_CHAR(BOMs.BLevel + 1, '009') ||
              (
              CASE BOMs.BLevel
                WHEN 0
                  THEN '000'
                  ELSE BOMs.Child_item
              END
            )
          ||
            esi2.ITEM_Number)
      END SortSequence
    , CASE :P_Sort
        WHEN 'Sequence'
          THEN (BOMs.SortSequence           ||
            TO_CHAR(BOMs.BLevel + 1, '009') ||
            TO_CHAR(ECB.ITEM_NUM, '0009'))
        WHEN 'Rank'
          THEN (BOMs.SortSequence           ||
            TO_CHAR(BOMs.BLevel + 1, '009') ||
            TO_CHAR(dense_rank() over (PARTITION BY BOMS.SortSequence ORDER BY
                                       ECB.Item_num), '0009'))
          ELSE (BOMs.SortSequence           ||
            TO_CHAR(BOMs.BLevel + 1, '009') ||
              (
              CASE BOMs.BLevel
                WHEN 0
                  THEN '000'
                  ELSE BOMs.Child_item
              END
            )
          ||
            esi2.ITEM_Number)
      END                     LineID
    , ECB.Effectivity_Date    EFFDate
    , ECB.Disable_date        Disable_Date
    , esi2.version_start_date ItemVersionStart
    , esi2.version_end_date   ItemVersionEnd
    , ECB.ITEM_NUM            SEQUENCE_NUM
    , esi2.acd_type           BOMID
    FROM
      BOMRev1                   BOMs
    , EGP_STRUCTURES_B          ESB
    , EGP_COMPONENTS_B          ECB
    , EGP_SYSTEM_ITEMS_B        ESI2
    , egp_reference_designators ERD
    , EGP_ITEM_CLASSES_TL       EICTL
    WHERE
      BOMs.COMPINVID                        = ESB.PK1_Value
      AND BOMS.COMPORGID                    = ESB.PK2_Value
      AND ESB.ALTERNATE_BOM_DESIGNATOR      ='Primary'
      AND ECB.BILL_SEQUENCE_ID              = ESB.SOURCE_BILL_SEQUENCE_ID
      AND ECB.IMPLEMENTATION_DATE IS NOT NULL
      AND ECB.effectivity_date              < COALESCE(
                                                        (
                                                          SELECT
                                                            end_effectivity_date
                                                          FROM
                                                            VersionDetails
                                                          WHERE
                                                            revision_id = :P_Rev1
                                                          FETCH FIRST 1 rows only
                                                       )
                                                       , SYSDATE)
      AND COALESCE(ECB.DISABLE_DATE, SYSDATE) >= COALESCE(
                                                           (
                                                             SELECT
                                                               end_effectivity_date
                                                             FROM
                                                               VersionDetails
                                                             WHERE
                                                               revision_id = :P_Rev1
                                                             FETCH FIRST 1 rows only
                                                          )
                                                          , SYSDATE)
      AND ECB.PK1_VALUE = ESI2.inventory_item_id
      AND ECB.PK2_VALUE = ESI2.inventory_organization_id
      AND esi2.acd_type IN ('PROD'
                          , 'HISTORY')
/*       AND TRUNC(esi2.version_start_date) < TRUNC(COALESCE(
                                                           (
                                                             SELECT
                                                               end_effectivity_date
                                                             FROM
                                                               VersionDetails
                                                             WHERE
                                                               revision_id = :P_Rev1
                                                             FETCH FIRST 1 rows only
                                                          )
                                                          , SYSDATE))
      AND COALESCE(esi2.version_end_date,SYSDATE) >= COALESCE(
                                                               (
                                                                 SELECT
                                                                   end_effectivity_date
                                                                 FROM
                                                                   VersionDetails
                                                                 WHERE
                                                                   revision_id = :P_Rev1
                                                                 FETCH FIRST 1 rows only
                                                              )
                                                              , SYSDATE) */
      AND ecb.component_sequence_id = erd.component_sequence_id(+)
      AND eictl.item_class_id       = esi2.item_catalog_group_id
      AND eictl.language            = 'US'
      AND
        (
          CASE
            WHEN :P_Level     = 'yes'
              AND BOMS.BLevel > 0
              THEN 2
              ELSE 1
          END
        )
      = 1
      AND
        (
          CASE
            WHEN :P_Qty0                 = 'yes'
              AND ECB.COMPONENT_QUANTITY = 0
              THEN 2
              ELSE 1
          END
        )
      = 1
  )
  -- select * from BOMRev1
, MatchERD1 AS
  (
    SELECT
      /*+ MATERIALIZE FULL PARALLEL */
      *
    FROM
      BOMRev1 MATCH_RECOGNIZE( partition by SortSequence ORDER BY RDListOrder measures match_number() AS mnumber, classifier() AS pattern_vrb ALL rows per MATCH AFTER MATCH skip past last row Pattern (S B*) define B AS (lengthb(s.RefDes) + SUM(Lengthb(concat(b.RefDes, ','))) + lengthb(',')) <= 4000 )
  )
  -- select * from MatchERD1
, TheBase1 AS
  (
    SELECT
      /*+ MATERIALIZE FULL PARALLEL */
      MaERD.PARENT_ITEM
    , MaERD.ParentItemDesc
    , MaERD.ParentItemID
    , MaERD.Revision
    , MaERD.BLevel
    , MaERD.CHILD_ITEM
    , MaERD.COMPINVID
    , MaERD.COMPORGID
    , MaERD.CHILD_DESC
    , MaERD.ParentFullSequence
    , MaERD.FullSequence
    , MaERD.ComponentParentSequence
    , MaERD.IC
    , MaERD.CLCO
    , MaERD.CHILD_QUANTITY
    , MaERD.EffectiveQuantity
    , MaERD.ChildSequence
    , MaERD.SortSequence
    , MaERD.LineID
    , MaERD.EFFDate
    , MaERD.Disable_Date
    , MaERD.ItemVersionStart
    , MaERD.ItemVersionEnd
    , MaERD.SEQUENCE_NUM
    , MaERD.BOMID
    , 'Buf' ||
        TO_CHAR(MaERD.mnumber)                                             BufName
    , listagg(MaERD.RefDes, ',') WITHIN GROUP (ORDER BY MaERD.RDListOrder) Listing
    FROM
      MatchERD1 MaERD
    GROUP BY
      MaERD.PARENT_ITEM
    , MaERD.ParentItemDesc
    , MaERD.ParentItemID
    , MaERD.Revision
    , MaERD.BLevel
    , MaERD.CHILD_ITEM
    , MaERD.COMPINVID
    , MaERD.COMPORGID
    , MaERD.CHILD_DESC
    , MaERD.ParentFullSequence
    , MaERD.FullSequence
    , MaERD.ComponentParentSequence
    , MaERD.IC
    , MaERD.CLCO
    , MaERD.CHILD_QUANTITY
    , MaERD.EffectiveQuantity
    , MaERD.ChildSequence
    , MaERD.SortSequence
    , MaERD.LineID
    , MaERD.EFFDate
    , MaERD.Disable_Date
    , MaERD.ItemVersionStart
    , MaERD.ItemVersionEnd
    , MaERD.SEQUENCE_NUM
    , MaERD.BOMID
    , 'Buf' ||
        TO_CHAR(MaERD.mnumber)
  )
, BOMList1 AS
  (
    SELECT *
    FROM
      (
        SELECT
          'first' BOMlabel
        , PARENT_ITEM
        , ParentItemDesc
        , ParentItemID
        , Revision
        , BLevel
        , CHILD_ITEM
        , COMPINVID
        , COMPORGID
        , CHILD_DESC
        , ParentFullSequence
        , FullSequence
        , ComponentParentSequence
        , IC
        , CLCO
        , CHILD_QUANTITY
        , EffectiveQuantity
        , ChildSequence
        , SortSequence
        , LineID
        , EFFDate
        , Disable_Date
        , ItemVersionStart
        , ItemVersionEnd
        , SEQUENCE_NUM
        , BOMID
        , BufName
        , Listing
        FROM
          (
            SELECT
              TheBase1.PARENT_ITEM
            , TheBase1.ParentItemDesc
            , TheBase1.ParentItemID
            , TheBase1.Revision
            , TheBase1.BLevel
            , TheBase1.CHILD_ITEM
            , TheBase1.COMPINVID
            , TheBase1.COMPORGID
            , TheBase1.CHILD_DESC
            , TheBase1.ParentFullSequence
            , TheBase1.FullSequence
            , TheBase1.ComponentParentSequence
            , TheBase1.IC
            , TheBase1.CLCO
            , TheBase1.CHILD_QUANTITY
            , TheBase1.EffectiveQuantity
            , TheBase1.ChildSequence
            , TheBase1.SortSequence
            , TheBase1.LineID
            , TheBase1.EFFDate
            , TheBase1.Disable_Date
            , TheBase1.ItemVersionStart
            , TheBase1.ItemVersionEnd
            , TheBase1.SEQUENCE_NUM
            , TheBase1.BOMID
            , TheBase1.BufName
            , TheBase1.Listing
            FROM
              TheBase1
            WHERE
              1                    = 1
              AND TheBase1.BLevel >= 0
              -- order by TheBase1.SortSequence
          )
      )
      Pivot ( MAX(Listing) FOR BufName IN ( 'Buf1' AS BUF1
                                         , 'Buf2'  AS BUF2
                                         , 'Buf3'  AS BUF3
                                         , 'Buf4'  AS BUF4
                                         , 'Buf5'  AS BUF5 ) )
  )
  -- select * from bomlist1 order by sortsequence
, BOMRev2
  (
    PARENT_ITEM
  , ParentItemDesc
  , ParentItemID
  , Revision
  , BLevel
  , CHILD_ITEM
  , COMPINVID
  , COMPORGID
  , CHILD_DESC
  , ParentFullSequence
  , FullSequence
  , ComponentParentSequence
  , IC
  , CLCO
  , CHILD_QUANTITY
  , EffectiveQuantity
  , ChildSequence
  , RDListOrder
  , RefDes
  , SortSequence
  , LineID
  , EFFDate
  , Disable_Date
  , ItemVersionStart
  , ItemVersionEnd
  , SEQUENCE_NUM
  , BOMID
  )
  AS
  (
    SELECT
      ''   PARENT_ITEM
    , ''   ParentItemDesc
    , NULL ParentItemID
    , (
        SELECT
          eirb_i.revision
        FROM
          VersionDetails eirb_i
        WHERE
          eirb_i.revision_id = :P_Rev2
        FETCH FIRST 1 rows only
      )
                                     Revision
    , 0                              BLevel
    , ESI2.ITEM_Number               CHILD_ITEM
    , esi2.inventory_item_id         COMPINVID
    , ESI2.inventory_organization_id COMPORGID
    , (
        SELECT
          ESIvl.DESCRIPTION
        FROM
          egp_system_items_tl esivl
        WHERE
          1                                  = 1
          AND esi2.inventory_organization_id = esivl.organization_id
          AND esi2.inventory_item_id         = esivl.inventory_item_id
          AND esivl.language                 = 'US'
        FETCH FIRST 1 rows only
      )
                                 CHILD_DESC
    , ''                         ParentFullSequence
    , '0-0/'                     FullSequence
    , 0                          ComponentParentSequence
    , ESI2.item_catalog_group_id IC
    , eictl.item_class_name      CLCO
    , 1                          CHILD_QUANTITY
    , 1                          EffectiveQuantity
    , 0                          ChildSequence
    , 1                          RDListOrder
    , '---'                      RefDes
    , TO_CHAR(1, '0009')         SortSequence
    , TO_CHAR(1, '0009')         LineID
    , esi2.version_start_date    EFFDate
    , esi2.version_end_date      Disable_Date
    , (
        SELECT
          effectivity_date
        FROM
          VersionDetails
        WHERE
          revision_id = :P_Rev2
        FETCH FIRST 1 rows only
      )
      ItemVersionStart
    , (
        SELECT
          end_effectivity_date
        FROM
          VersionDetails
        WHERE
          revision_id = :P_Rev2
        FETCH FIRST 1 rows only
      )
                    ItemVersionEnd
    , 0             SEQUENCE_NUM
    , esi2.acd_type BOMID
    FROM
      EGP_SYSTEM_ITEMS_b  ESI2
    , egp_item_classes_TL eictl
    WHERE
      1                                  = 1
      AND ESI2.inventory_organization_id =
      (
        SELECT
          organization_id
        FROM
          inv_org_parameters
        WHERE
          organization_id = master_organization_id
        FETCH FIRST 1 rows only
      )
      AND ESI2.ITEM_NUMBER        = :P_Item2
      AND esi2.version_start_date =
      (
        SELECT
          LatestStartDate
        FROM
          VersionDetails
        WHERE
          revision_id= :P_Rev2
        FETCH FIRST 1 rows only
      )
      AND esi2.acd_type IN ('PROD'
                          , 'HISTORY')
      AND eictl.item_class_id(+) = esi2.item_catalog_group_id
      AND
      (
        eictl.language          = 'US'
        OR eictl.language IS NULL
      )
    UNION ALL
    SELECT
      /*+ FULL PARALLEL */
      BOMs.CHILD_ITEM PARENT_ITEM
    , BOMS.CHILD_DESC ParentItemDesc
    , BOMS.Compinvid  ParentItemID
    ,
      (
        CASE
          WHEN
            (
              SELECT
                VerDet.end_effectivity_date
              FROM
                VersionDetails VerDet
              WHERE
                VerDet.revision_id = :P_Rev2
              FETCH FIRST 1 rows only
            )
            IS NOT NULL
            THEN
            (
              SELECT
                eirb_i.revision
              FROM
                egp_item_revisions_b eirb_i
              WHERE
                eirb_i.inventory_item_id    = esi2.inventory_item_id
                AND eirb_i.organization_id  = esi2.inventory_organization_id
                AND eirb_i.effectivity_date <
                (
                  SELECT
                    COALESCE(VerDet.end_effectivity_date,SYSDATE)
                  FROM
                    VersionDetails VerDet
                  WHERE
                    VerDet.revision_id = :P_Rev2
                  FETCH FIRST 1 rows only
                )
                AND COALESCE(eirb_i.end_effectivity_date,SYSDATE) >=
                (
                  SELECT
                    COALESCE(VerDet.end_effectivity_date,SYSDATE)
                  FROM
                    VersionDetails VerDet
                  WHERE
                    VerDet.revision_id = :P_Rev2
                  FETCH FIRST 1 rows only
                )
              FETCH FIRST 1 rows only
            )
            ELSE
                 (
                   SELECT
                     eirb_i.revision
                   FROM
                     egp_item_revisions_b eirb_i
                   WHERE
                     eirb_i.inventory_item_id   = esi2.inventory_item_id
                     AND eirb_i.organization_id = esi2.organization_id
                     AND TRUNC(SYSDATE) BETWEEN TRUNC(eirb_i.EFFECTIVITY_DATE) AND TRUNC(NVL(eirb_i.END_EFFECTIVITY_DATE-1,SYSDATE+1))
                     AND eirb_i.implementation_date IS NOT NULL
                   FETCH FIRST 1 rows only
            )
        END
      )
                                     Revision
    , BOMs.BLevel + 1                BLevel
    , esi2.ITEM_Number               CHILD_ITEM
    , esi2.inventory_item_id         COMPINVID
    , ESI2.inventory_ORGANIZATION_ID COMPORGID
    , (
        SELECT
          ESIvl.DESCRIPTION
        FROM
          egp_system_items_tl esivl
        WHERE
          1                                  = 1
          AND esi2.inventory_organization_id = esivl.organization_id
          AND esi2.inventory_item_id         = esivl.inventory_item_id
          AND esivl.language                 = 'US'
        FETCH FIRST 1 rows only
      )
                        CHILD_DESC
    , BOMs.FullSequence ParentFullSequence
    , BOMs.FullSequence       ||
        TO_CHAR(BOMs.BLevel)  ||
      '-'                     ||
        TO_CHAR(ECB.ITEM_NUM) ||
      '/'                                             FullSequence
    , BOMs.ChildSequence                              ComponentParentSequence
    , ESI2.item_catalog_group_id                      IC
    , eictl.item_class_name                           CLCO
    , ECB.COMPONENT_QUANTITY                          CHILD_QUANTITY
    , ECB.COMPONENT_QUANTITY * BOMs.EffectiveQuantity EffectiveQuantity
    , ECB.COMPONENT_SEQUENCE_ID                       ChildSequence
    , Row_Number() over (PARTITION BY ECB.component_sequence_id ORDER BY
                         erd.component_reference_designator) RDListOrder
    , COALESCE(erd.component_reference_designator, '---')    RefDes
    ,
       -- BOMs.SortSequence || to_char(BOMs.BLevel + 1, '009') || to_char(ECB.ITEM_NUM, '0009')
      -- SortSequence,
       -- BOMs.SortSequence || to_char(BOMs.BLevel + 1, '009') || to_char(ECB.ITEM_NUM, '0009')
      -- LineID,
       CASE :P_Sort
        WHEN 'Rank'
          THEN (BOMs.SortSequence           ||
            TO_CHAR(BOMs.BLevel + 1, '009') ||
            TO_CHAR(dense_rank() over (PARTITION BY BOMS.SortSequence ORDER BY
                                       ECB.Item_num), '0009'))
        WHEN 'Sequence'
          THEN (BOMs.SortSequence           ||
            TO_CHAR(BOMs.BLevel + 1, '009') ||
            TO_CHAR(ECB.ITEM_NUM, '0009'))
          ELSE (BOMs.SortSequence           ||
            TO_CHAR(BOMs.BLevel + 1, '009') ||
              (
              CASE BOMs.BLevel
                WHEN 0
                  THEN '000'
                  ELSE BOMs.Child_item
              END
            )
          ||
            esi2.ITEM_Number)
      END SortSequence
    , CASE :P_Sort
        WHEN 'Sequence'
          THEN (BOMs.SortSequence           ||
            TO_CHAR(BOMs.BLevel + 1, '009') ||
            TO_CHAR(ECB.ITEM_NUM, '0009'))
        WHEN 'Rank'
          THEN (BOMs.SortSequence           ||
            TO_CHAR(BOMs.BLevel + 1, '009') ||
            TO_CHAR(dense_rank() over (PARTITION BY BOMS.SortSequence ORDER BY
                                       ECB.Item_num), '0009'))
          ELSE (BOMs.SortSequence           ||
            TO_CHAR(BOMs.BLevel + 1, '009') ||
              (
              CASE BOMs.BLevel
                WHEN 0
                  THEN '000'
                  ELSE BOMs.Child_item
              END
            )
          ||
            esi2.ITEM_Number)
      END                     LineID
    , ECB.Effectivity_Date    EFFDate
    , ECB.Disable_date        Disable_Date
    , esi2.version_start_date ItemVersionStart
    , esi2.version_end_date   ItemVersionEnd
    , ECB.ITEM_NUM            SEQUENCE_NUM
    , esi2.acd_type           BOMID
    FROM
      BOMRev2                   BOMs
    , EGP_STRUCTURES_B          ESB
    , EGP_COMPONENTS_B          ECB
    , EGP_SYSTEM_ITEMS_B        ESI2
    , egp_reference_designators ERD
    , EGP_ITEM_CLASSES_TL       EICTL
    WHERE
      BOMs.COMPINVID                        = ESB.PK1_Value
      AND BOMS.COMPORGID                    = ESB.PK2_Value
      AND ESB.ALTERNATE_BOM_DESIGNATOR      ='Primary'
      AND ECB.BILL_SEQUENCE_ID              = ESB.SOURCE_BILL_SEQUENCE_ID
      AND ECB.IMPLEMENTATION_DATE IS NOT NULL
      AND ECB.effectivity_date              < COALESCE(
                                                        (
                                                          SELECT
                                                            end_effectivity_date
                                                          FROM
                                                            VersionDetails
                                                          WHERE
                                                            revision_id = :P_Rev2
                                                          FETCH FIRST 1 rows only
                                                       )
                                                       , SYSDATE)
      AND COALESCE(ECB.DISABLE_DATE, SYSDATE) >= COALESCE(
                                                           (
                                                             SELECT
                                                               end_effectivity_date
                                                             FROM
                                                               VersionDetails
                                                             WHERE
                                                               revision_id = :P_Rev2
                                                             FETCH FIRST 1 rows only
                                                          )
                                                          , SYSDATE)
      AND ECB.PK1_VALUE = ESI2.inventory_item_id
      AND ECB.PK2_VALUE = ESI2.inventory_organization_id
      AND esi2.acd_type IN ('PROD'
                          , 'HISTORY')
      AND TRUNC(esi2.version_start_date) < TRUNC(COALESCE(
                                                           (
                                                             SELECT
                                                               end_effectivity_date
                                                             FROM
                                                               VersionDetails
                                                             WHERE
                                                               revision_id = :P_Rev2
                                                             FETCH FIRST 1 rows only
                                                          )
                                                          , SYSDATE))
      AND COALESCE(esi2.version_end_date,SYSDATE) >= COALESCE(
                                                               (
                                                                 SELECT
                                                                   end_effectivity_date
                                                                 FROM
                                                                   VersionDetails
                                                                 WHERE
                                                                   revision_id = :P_Rev2
                                                                 FETCH FIRST 1 rows only
                                                              )
                                                              , SYSDATE)
      AND ecb.component_sequence_id = erd.component_sequence_id(+)
      AND eictl.item_class_id       = esi2.item_catalog_group_id
      AND eictl.language            = 'US'
      AND
        (
          CASE
            WHEN :P_Level     = 'yes'
              AND BOMS.BLevel > 0
              THEN 2
              ELSE 1
          END
        )
      = 1
      AND
        (
          CASE
            WHEN :P_Qty0                 = 'yes'
              AND ECB.COMPONENT_QUANTITY = 0
              THEN 2
              ELSE 1
          END
        )
      = 1
  )
  -- select * from BOMRev2     	
, MatchERD2 AS
  (
    SELECT
      /*+ MATERIALIZE FULL PARALLEL */
      *
    FROM
      BOMRev2 MATCH_RECOGNIZE( partition by SortSequence ORDER BY RDListOrder measures match_number() AS mnumber, classifier() AS pattern_vrb ALL rows per MATCH AFTER MATCH skip past last row Pattern (S B*) define B AS (lengthb(s.RefDes) + SUM(Lengthb(concat(b.RefDes, ','))) + lengthb(',')) <= 4000 )
  )
  -- select * from MatchERD2
, TheBase2 AS
  (
    SELECT
      /*+ MATERIALIZE FULL PARALLEL */
      MaERD.PARENT_ITEM
    , MaERD.ParentItemDesc
    , MaERD.ParentItemID
    , MaERD.Revision
    , MaERD.BLevel
    , MaERD.CHILD_ITEM
    , MaERD.COMPINVID
    , MaERD.COMPORGID
    , MaERD.CHILD_DESC
    , MaERD.ParentFullSequence
    , MaERD.FullSequence
    , MaERD.ComponentParentSequence
    , MaERD.IC
    , MaERD.CLCO
    , MaERD.CHILD_QUANTITY
    , MaERD.EffectiveQuantity
    , MaERD.ChildSequence
    , MaERD.SortSequence
    , MaERD.LineID
    , MaERD.EFFDate
    , MaERD.Disable_Date
    , MaERD.ItemVersionStart
    , MaERD.ItemVersionEnd
    , MaERD.SEQUENCE_NUM
    , MaERD.BOMID
    , 'Buf' ||
        TO_CHAR(MaERD.mnumber)                                             BufName
    , listagg(MaERD.RefDes, ',') WITHIN GROUP (ORDER BY MaERD.RDListOrder) Listing
    FROM
      MatchERD2 MaERD
    GROUP BY
      MaERD.PARENT_ITEM
    , MaERD.ParentItemDesc
    , MaERD.ParentItemID
    , MaERD.Revision
    , MaERD.BLevel
    , MaERD.CHILD_ITEM
    , MaERD.COMPINVID
    , MaERD.COMPORGID
    , MaERD.CHILD_DESC
    , MaERD.ParentFullSequence
    , MaERD.FullSequence
    , MaERD.ComponentParentSequence
    , MaERD.IC
    , MaERD.CLCO
    , MaERD.CHILD_QUANTITY
    , MaERD.EffectiveQuantity
    , MaERD.ChildSequence
    , MaERD.SortSequence
    , MaERD.LineID
    , MaERD.EFFDate
    , MaERD.Disable_Date
    , MaERD.ItemVersionStart
    , MaERD.ItemVersionEnd
    , MaERD.SEQUENCE_NUM
    , MaERD.BOMID
    , 'Buf' ||
        TO_CHAR(MaERD.mnumber)
  )
, BOMList2 AS
  (
    SELECT *
    FROM
      (
        SELECT
          'second' BOMlabel
        , PARENT_ITEM
        , ParentItemDesc
        , ParentItemID
        , Revision
        , BLevel
        , CHILD_ITEM
        , COMPINVID
        , COMPORGID
        , CHILD_DESC
        , ParentFullSequence
        , FullSequence
        , ComponentParentSequence
        , IC
        , CLCO
        , CHILD_QUANTITY
        , EffectiveQuantity
        , ChildSequence
        , SortSequence
        , LineID
        , EFFDate
        , Disable_Date
        , ItemVersionStart
        , ItemVersionEnd
        , SEQUENCE_NUM
        , BOMID
        , BufName
        , Listing
        FROM
          (
            SELECT
              TheBase2.PARENT_ITEM
            , TheBase2.ParentItemDesc
            , TheBase2.ParentItemID
            , TheBase2.Revision
            , TheBase2.BLevel
            , TheBase2.CHILD_ITEM
            , TheBase2.COMPINVID
            , TheBase2.COMPORGID
            , TheBase2.CHILD_DESC
            , TheBase2.ParentFullSequence
            , TheBase2.FullSequence
            , TheBase2.ComponentParentSequence
            , TheBase2.IC
            , TheBase2.CLCO
            , TheBase2.CHILD_QUANTITY
            , TheBase2.EffectiveQuantity
            , TheBase2.ChildSequence
            , TheBase2.SortSequence
            , TheBase2.LineID
            , TheBase2.EFFDate
            , TheBase2.Disable_Date
            , TheBase2.ItemVersionStart
            , TheBase2.ItemVersionEnd
            , TheBase2.SEQUENCE_NUM
            , TheBase2.BOMID
            , TheBase2.BufName
            , TheBase2.Listing
            FROM
              TheBase2
            WHERE
              1                    = 1
              AND TheBase2.BLevel >= 0
              -- order by TheBase2.SortSequence
          )
      )
      Pivot ( MAX(Listing) FOR BufName IN ( 'Buf1' AS BUF1
                                         , 'Buf2'  AS BUF2
                                         , 'Buf3'  AS BUF3
                                         , 'Buf4'  AS BUF4
                                         , 'Buf5'  AS BUF5 ) )
  )
  -- select * from BOMList2
  -- union all
  -- select * from BOMList1
, JoinBOMs AS
  (
    SELECT
      /*+ FULL PARALLEL */
      CASE
        WHEN BOM1.BLevel IS NULL
          THEN BOM2.BLevel
        WHEN BOM2.BLevel IS NULL
          THEN BOM1.BLevel
          ELSE BOM1.BLevel
      END BOMLevel
    , CASE
        WHEN BOM1.SEQUENCE_NUM IS NULL
          THEN BOM2.SEQUENCE_NUM
        WHEN BOM2.SEQUENCE_NUM IS NULL
          THEN BOM1.SEQUENCE_NUM
          ELSE BOM1.SEQUENCE_NUM
      END Sequence_Num
    , CASE
        WHEN BOM1.PARENT_ITEM IS NULL
          THEN BOM2.PARENT_ITEM
        WHEN BOM2.PARENT_ITEM IS NULL
          THEN BOM1.PARENT_ITEM
          ELSE BOM1.PARENT_ITEM
      END ParentItem
    , BOM1.ParentItemDesc
    , BOM1.Parent_Item SBS1Parent_item
    , BOM2.Parent_Item SBS2Parent_item
    , CASE
        WHEN BOM1.ParentItemDesc IS NULL
          THEN BOM2.ParentItemDesc
        WHEN BOM2.ParentItemDesc IS NULL
          THEN BOM1.ParentItemDesc
          ELSE BOM1.ParentItemDesc
      END                    ParentDescription
    , BOM1.ParentItemDesc    SBS1ParentItemDesc
    , BOM2.ParentItemDesc    SBS2ParentItemDesc
    , BOM1.SEQUENCE_NUM      SBS1_SequenceNum
    , BOM2.SEQUENCE_NUM      SBS2_SequenceNum
    , BOM1.Revision          I1_Revision
    , BOM2.Revision          I2_Revision
    , BOM1.Child_Item        I1_Item
    , BOM2.Child_Item        I2_Item
    , BOM1.CHILD_DESC        I1_Description
    , BOM2.CHILD_DESC        I2_Description
    , BOM1.clco              I1_Class
    , BOM2.clco              I2_Class
    , BOM1.CHILD_QUANTITY    I1_Quantity
    , BOM2.CHILD_QUANTITY    I2_Quantity
    , BOM1.EffectiveQuantity I1_EffectiveQuantity
    , BOM2.EffectiveQuantity I2_EffectiveQuantity
    , CASE
        WHEN (
            BOM1.Child_item     IS NOT NULL
            AND BOM2.Child_item IS NOT NULL
          )
          AND BOM1.SEQUENCE_NUM   = BOM2.SEQUENCE_NUM
          AND BOM1.Revision       = BOM2.Revision
          AND BOM1.CHILD_QUANTITY = BOM2.CHILD_QUANTITY
          AND BOM1.Child_item     = BOM2.Child_Item
          THEN 'match'
        WHEN BOM1.Child_item      IS NULL
          AND BOM2.Child_item IS NOT NULL
          THEN 'added'
        WHEN BOM1.Child_item IS NOT NULL
          AND BOM2.Child_item    IS NULL
          THEN 'removed'
          ELSE 'change'
      END CompMatch
    , CASE
        WHEN (
            BOM1.BUF1 = BOM2.BUF1
            OR (
              BOM1.BUF1           = '---'
              AND BOM2.Buf1 IS NULL
            )
            OR (
              BOM1.BUF1 IS NULL
              AND BOM2.buf1   = '---'
            )
          )
          AND (
            BOM1.BUF2 = BOM2.BUF2
            OR (
              BOM1.BUF2     IS NULL
              AND BOM1.BUF2 IS NULL
            )
          )
          AND (
            BOM1.BUF3 = BOM2.BUF3
            OR (
              BOM1.BUF3     IS NULL
              AND BOM1.BUF3 IS NULL
            )
          )
          AND (
            BOM1.BUF4 = BOM2.BUF4
            OR (
              BOM1.BUF4     IS NULL
              AND BOM1.BUF4 IS NULL
            )
          )
          AND (
            BOM1.BUF5 = BOM2.BUF5
            OR (
              BOM1.BUF5     IS NULL
              AND BOM1.BUF5 IS NULL
            )
          )
          THEN 'match'
          ELSE 'change'
      END       RefDesMatch
    , BOM1.BUF1 I1_Buf1
    , BOM2.BUF1 I2_Buf1
    , BOM1.BUF2 I1_Buf2
    , BOM2.BUF2 I2_Buf2
    , BOM1.BUF3 I1_Buf3
    , BOM2.BUF3 I2_Buf3
    , BOM1.BUF4 I1_Buf4
    , BOM2.BUF4 I2_Buf4
    , BOM1.BUF5 I1_Buf5
    , BOM2.BUF5 I2_Buf5
    , CASE
        WHEN BOM1.SortSequence IS NULL
          THEN BOM2.SortSequence
        WHEN BOM2.SortSequence IS NULL
          THEN BOM1.SortSequence
          ELSE BOM1.SortSequence
      END SortSequence
    FROM
      BOMList1 BOM1
      FULL JOIN
        BOMList2 BOM2
        ON
          BOM1.LineID = BOM2.LineID
  )
-- select * from JoinBOMs
SELECT
  BOMLevel
, Sequence_Num
, ParentItem
, ParentDescription
, I1_Revision
, I2_Revision
, I1_Item
, I2_Item
, I1_Description
, I2_Description
, I1_Class
, I2_Class
, I1_Quantity
, I2_Quantity
, I1_EffectiveQuantity
, I2_EffectiveQuantity
, CompMatch
, RefDesMatch
, I1_Buf1
, I2_Buf1
, I1_Buf2
, I2_Buf2
, I1_Buf3
, I2_Buf3
, I1_Buf4
, I2_Buf4
, I1_Buf5
, I2_Buf5
, SortSequence
, SBS1Parent_item
, SBS2Parent_item
, SBS1ParentItemDesc
, SBS2ParentItemDesc
, SBS1_SequenceNum
, SBS2_SequenceNum
, '          ' NullColumn
FROM
  JoinBOMs
WHERE
  1            = 1
  AND BOMLevel > 0
ORDER BY
  SortSequence