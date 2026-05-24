import { Module } from '@nestjs/common';
import { CoreModule } from '@core/core.module';
import { CustomersModule } from './customers/customers.module';

@Module({

  imports: [
    CoreModule,
    CustomersModule
  ],
})
export class AppModule { }
