//
//  StoreView_iPad.h
//  Speakermate
//
//  Created by Alexander Troitsky on 23.04.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CellStore.h"

@interface StoreView_iPad : UIViewController<UINavigationBarDelegate, UITableViewDelegate, UITableViewDataSource>
{
    NSArray *itemsArray;
    NSArray *itemsDescriptonArray;
    IBOutlet UITableView *itemsTable;
    IBOutlet CellStore *cellStore;
    
    NSString *header;
    
    
}

@property (nonatomic, strong) NSString *header;


@end
